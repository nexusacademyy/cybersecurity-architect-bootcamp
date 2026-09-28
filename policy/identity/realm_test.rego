# Tests for the sign-in rules: one clean realm, then one change per rule
# that must make exactly that rule fire.
package kestrel.realm_test

import data.kestrel.realm

bff := {"clientId": "customer-bff", "publicClient": false, "standardFlowEnabled": true,
	"attributes": {"pkce.code.challenge.method": "S256"}}

portal := {"clientId": "customer-portal", "publicClient": true, "standardFlowEnabled": true,
	"attributes": {"pkce.code.challenge.method": "S256", "kestrel.retire-by": "2027-03-31"}}

good := {"clients": [bff, portal], "accessTokenLifespan": 300, "ssoSessionIdleTimeout": 1800,
	"ssoSessionMaxLifespan": 36000, "revokeRefreshToken": true, "refreshTokenMaxReuse": 0}

fires(id, m) if {
	some msg in realm.deny with input as m
	startswith(msg, id)
}

test_clean_realm_passes if {
	count(realm.deny) == 0 with input as good
}

test_id01_no_pkce if {
	fires("ID01", object.union(good, {"clients": [object.remove(bff, ["attributes"])]}))
}

test_id02_password_grant if {
	fires("ID02", object.union(good, {"clients": [bff, object.union(portal, {"directAccessGrantsEnabled": true})]}))
}

test_id03_bff_missing if {
	fires("ID03", object.union(good, {"clients": [portal]}))
}

test_id03_bff_public if {
	fires("ID03", object.union(good, {"clients": [object.union(bff, {"publicClient": true})]}))
}

test_id04_unset_is_not_a_decision if {
	fires("ID04", object.remove(good, ["accessTokenLifespan"]))
}

test_id05_long_session if {
	fires("ID05", object.union(good, {"ssoSessionMaxLifespan": 86400}))
}

test_id06_reuse if {
	fires("ID06", object.union(good, {"refreshTokenMaxReuse": 2}))
}

test_id07_no_retire_date if {
	fires("ID07", object.union(good, {"clients": [bff, object.remove(portal, ["attributes"])]}))
}
