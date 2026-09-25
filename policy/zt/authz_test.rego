# Tests for the access policy: every allow and deny shown in the bench labs.
# Tokens are signed here with a key that exists only in this file.
package kestrel.authz_test

import data.kestrel.authz

idp := {"issuer": "kestrel-bench", "test_key": "test-only-key"}

token(sub, role, org, exp) := io.jwt.encode_sign({"alg": "HS256", "typ": "JWT"},
	{"iss": "kestrel-bench", "sub": sub, "role": role, "org": org, "exp": exp},
	{"kty": "oct", "k": base64url.encode_no_pad("test-only-key")})

acme := token("acme-01", "customer", "acme-tools", 4102444800) # expires 2100
north := token("nh-7", "partner", "north-haul", 4102444800)
d42 := token("drv-042", "driver", "kestrel", 4102444800)
d107 := token("drv-107", "driver", "kestrel", 4102444800)
late := token("acme-01", "customer", "acme-tools", 1000000000) # expired 2001

req(tok, method, path, phone) := {"attributes": {
	"request": {"http": {"method": method, "path": path,
		"headers": {"authorization": concat(" ", ["Bearer", tok])}}},
	"source": {"principal": concat("", ["urn:kestrel:device:", phone])},
}}

ask(tok, method, path) := d if {
	d := authz.decision with input as req(tok, method, path, "-") with data.idp as idp
}

on_phone(tok, phone) := d if {
	d := authz.decision with input as req(tok, "GET", "/driver/jobs", phone)
		with data.idp as idp
}

no(reason) := sprintf("denied: %s\n", [reason])

# Customers and partners (A4, R04)
test_customer_reads_own_shipment if ask(acme, "GET", "/shipments/S-1001").allowed

test_customer_denied_other_customer if {
	ask(acme, "GET", "/shipments/S-1002").body == no("not your shipment")
}

test_customer_denied_unknown if {
	ask(acme, "GET", "/shipments/S-9999").body == no("unknown shipment")
}

test_customer_books if ask(acme, "POST", "/bookings").allowed

test_partner_reads_carried if ask(north, "GET", "/shipments/S-1003").allowed

test_partner_denied_not_carried if {
	ask(north, "GET", "/shipments/S-1002").body == no("not your shipment")
}

test_partner_cannot_book if ask(north, "POST", "/bookings").http_status == 403

# Identity: 401 when we do not know who is asking
test_no_token_is_401 if ask("", "GET", "/shipments/S-1001").http_status == 401

test_expired_token_is_401 if ask(late, "GET", "/shipments/S-1001").http_status == 401

test_health_for_anyone if ask("", "GET", "/health").allowed

# Drivers and devices (C02)
test_driver_on_assigned_phone if on_phone(d42, "phone-17").allowed

test_driver_on_other_phone if {
	on_phone(d107, "phone-17").body == no("phone not assigned to this driver")
}

test_driver_on_unpatched_phone if {
	on_phone(d107, "phone-23").body == no("device not compliant, patch level below minimum")
}

test_driver_disk_not_encrypted if {
	d := on_phone(d42, "phone-17") with data.devices["phone-17"].disk_encrypted as false
	d.body == no("device not compliant, disk not encrypted")
}

test_driver_without_certificate if {
	r := json.remove(req(d42, "GET", "/driver/jobs", "-"), ["attributes/source"])
	d := authz.decision with input as r with data.idp as idp
	d.body == no("no device certificate")
}
