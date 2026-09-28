# Kestrel Freight (fictional): the sign-in decisions for the customer platform,
# as rules over a Keycloak realm - the file before import, or the live server.
# Sources: ADR-0038 (BFF), Section 14 session decisions, RFC 9700 (OAuth BCP).
package kestrel.realm

clients := object.get(input, "clients", [])

# ID01 a client that sends a browser through sign-in uses PKCE S256 (RFC 9700 2.1.1)
deny contains sprintf("ID01 %s: code flow without PKCE S256", [c.clientId]) if {
	some c in clients
	c.standardFlowEnabled
	object.get(c, ["attributes", "pkce.code.challenge.method"], "") != "S256"
}

# ID02 no implicit grant, no password grant (RFC 9700 2.1.2 and 2.4)
deny contains sprintf("ID02 %s: implicit or password grant on", [c.clientId]) if {
	some c in clients
	some g in ["implicitFlowEnabled", "directAccessGrantsEnabled"]
	object.get(c, g, false) == true
}

# ID03 ADR-0038: the BFF is a confidential client - tokens stay on the server
deny contains "ID03 customer-bff: missing - ADR-0038 needs it" if {
	not bff
}

deny contains "ID03 customer-bff: public client - tokens would reach the browser" if {
	bff.publicClient == true
}

bff := c if {
	some c in clients
	c.clientId == "customer-bff"
}

# ID04 access tokens live five minutes at most, and the file SAYS so
deny contains sprintf("ID04 access token lifespan %v: set it, at most 300 s", [v]) if {
	v := object.get(input, "accessTokenLifespan", "unset")
	not at_most(v, 300)
}

# ID05 a session ends: idle at most 30 min, absolute at most 10 h
deny contains sprintf("ID05 session idle %v: set it, at most 1800 s", [v]) if {
	v := object.get(input, "ssoSessionIdleTimeout", "unset")
	not at_most(v, 1800)
}

deny contains sprintf("ID05 session max %v: set it, at most 36000 s", [v]) if {
	v := object.get(input, "ssoSessionMaxLifespan", "unset")
	not at_most(v, 36000)
}

# ID06 refresh tokens rotate: each one works once
deny contains "ID06 refresh tokens do not rotate" if {
	not object.get(input, "revokeRefreshToken", false)
}

deny contains "ID06 refresh tokens do not rotate" if {
	object.get(input, "refreshTokenMaxReuse", 0) != 0
}

# ID07 a public browser client is only allowed with a retirement date
deny contains sprintf("ID07 %s: public client with no kestrel.retire-by", [c.clientId]) if {
	some c in clients
	c.publicClient == true
	not c.attributes["kestrel.retire-by"]
}

at_most(v, n) if {
	is_number(v)
	v > 0
	v <= n
}
