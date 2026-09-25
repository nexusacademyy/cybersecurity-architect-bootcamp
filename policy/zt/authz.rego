# The access policy the PEP enforces. Version 3: the device is an input too.
package kestrel.authz

http := input.attributes.request.http

# Identity: a valid token from the (test) issuer, or nothing at all.
claims := c if {
	[scheme, token] := split(http.headers.authorization, " ")
	lower(scheme) == "bearer"
	[valid, _, c] := io.jwt.decode_verify(token, {"secret": data.idp.test_key, "iss": data.idp.issuer})
	valid
}

shipment_id := id if {
	["", "shipments", id] = split(http.path, "/")
}

# The rules. Anything no rule allows is denied.
allow if {
	http.method == "GET"
	http.path == "/health"
}

allow if {  # a customer reads its own shipments (A4, R04)
	http.method == "GET"
	claims.role == "customer"
	data.shipments[shipment_id].customer == claims.org
}

allow if {  # a partner carrier reads the shipments it carries (A4, R04)
	http.method == "GET"
	claims.role == "partner"
	claims.org in data.shipments[shipment_id].carriers
}

allow if {  # only customers book
	http.method == "POST"
	http.path == "/bookings"
	claims.role == "customer"
}

allow if {  # a driver reads jobs only from a compliant phone assigned to them (C02)
	http.method == "GET"
	http.path == "/driver/jobs"
	claims.role == "driver"
	device.driver == claims.sub
	count(posture_gaps) == 0
}

# The device: the phone named in the client certificate, looked up in the
# phone management export (devices.json). No certificate, no device.
device := data.devices[id] if {
	p := input.attributes.source.principal
	startswith(p, "urn:kestrel:device:")
	id := substring(p, count("urn:kestrel:device:"), -1)
}

posture_gaps contains "not managed" if not device.managed
posture_gaps contains "disk not encrypted" if not device.disk_encrypted
posture_gaps contains "patch level below minimum" if device.os_patch < data.posture.min_os_patch

# The answer the PEP enforces, with a reason whenever it says no.
decision := {"allowed": true, "headers": {"x-kestrel-subject": subject}} if allow
else := {"allowed": false, "http_status": 401, "body": "denied: no valid token\n"} if not claims
else := {"allowed": false, "http_status": 403, "body": sprintf("denied: %s\n", [reason])}

subject := claims.sub if claims
else := "-"

reason := "no device certificate" if {
	http.path == "/driver/jobs"
	not input.attributes.source.principal
} else := "unknown device" if {
	http.path == "/driver/jobs"
	not device
} else := "phone not assigned to this driver" if {
	http.path == "/driver/jobs"
	device.driver != claims.sub
} else := concat(", ", ["device not compliant", concat(", ", posture_gaps)]) if {
	http.path == "/driver/jobs"
	count(posture_gaps) > 0
} else := "unknown shipment" if {
	shipment_id
	not data.shipments[shipment_id]
} else := "not your shipment" if shipment_id
else := sprintf("role %s may not %s %s", [claims.role, http.method, http.path])
