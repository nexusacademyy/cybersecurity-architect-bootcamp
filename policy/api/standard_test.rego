# policy/api/standard_test.rego - each rule seen passing and failing.
package kestrel.api_test

import rego.v1

import data.kestrel.api

good := {
	"servers": [{"url": "https://api.kestrel.example"}],
	"components": {"securitySchemes": {"kestrel-realm": {"type": "openIdConnect"}}},
	"paths": {
		"/health": {"get": {"security": [], "x-kestrel-public": "probe", "responses": {"200": {}}}},
		"/shipments/{id}": {"get": {"responses": {"200": {}, "401": {}, "403": {}, "429": {}}}},
		"/bookings": {"post": {
			"requestBody": {"content": {"application/json": {"schema": {"properties": {"to": {"type": "string", "maxLength": 64}}}}}},
			"responses": {"201": {}, "401": {}, "403": {}, "413": {}},
		}},
	},
}

test_good_spec_passes if count(api.deny) == 0 with input as good

test_api01_public_needs_reason if {
	some m in api.deny with input as json.remove(good, ["paths/~1health/get/x-kestrel-public"])
	startswith(m, "API-01")
}

test_api02_api_key_refused if {
	some m in api.deny with input as json.patch(good, [{"op": "add", "path": "components/securitySchemes/k", "value": {"type": "apiKey"}}])
	startswith(m, "API-02")
}

test_api03_plain_http_refused if {
	some m in api.deny with input as json.patch(good, [{"op": "add", "path": "servers/-", "value": {"url": "http://x.example"}}])
	startswith(m, "API-03")
}

test_api04_missing_429 if {
	some m in api.deny with input as json.remove(good, ["paths/~1shipments~1{id}/get/responses/429"])
	m == "API-04 GET /shipments/{id}: response 429 not documented"
}

test_api05_string_without_max if {
	some m in api.deny with input as json.remove(good, ["paths/~1bookings/post/requestBody/content/application~1json/schema/properties/to/maxLength"])
	startswith(m, "API-05")
}
