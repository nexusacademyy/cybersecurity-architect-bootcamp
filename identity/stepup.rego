package kestrel.stepup

# Changing a delivery address is a sensitive action (A3, R02): the Shipment API
# accepts it only from a gold sign-in - password plus one-time code - that is
# less than five minutes old. Anything less gets the RFC 9470 challenge back.

max_age := 300

claims := c if {
	[ok, _, c] := io.jwt.decode_verify(input.token, {
		"cert": data.jwks,
		"iss": "http://127.0.0.1:8180/realms/kestrel",
		"aud": "shipment-api",
	})
	ok
}

age := (time.now_ns() / 1000000000) - claims.auth_time

decision := {"status": 401, "challenge": "Bearer error=\"invalid_token\""} if not claims

else := {"status": 200, "allowed": "change delivery address"} if {
	claims.acr == "gold"
	age <= max_age
}

else := {"status": 401, "challenge": sprintf(
	"Bearer error=\"insufficient_user_authentication\", acr_values=\"gold\", max_age=%d",
	[max_age],
)}
