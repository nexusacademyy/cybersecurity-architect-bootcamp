# policy/api/standard.rego - Kestrel's API standard (api/STANDARD.md) as policy.
# Input: one OpenAPI document. Every deny names the rule it breaks.
package kestrel.api

import rego.v1

methods := {"get", "put", "post", "patch", "delete"}

operations contains [path, m, op] if {
	some path, item in input.paths
	some m, op in item
	m in methods
}

# API-01 an operation may drop authentication only with a written reason
deny contains sprintf("API-01 %s %s: security removed, no x-kestrel-public reason",
	[upper(m), path]) if {
	some [path, m, op] in operations
	op.security == []
	not op["x-kestrel-public"]
}

# API-02 the only way in is a token from Kestrel's realm
deny contains sprintf("API-02 scheme %s: type %s, only openIdConnect (the realm)",
	[name, s.type]) if {
	some name, s in input.components.securitySchemes
	s.type != "openIdConnect"
}

# API-03 no plain http server
deny contains sprintf("API-03 server %s: not https", [s.url]) if {
	some s in input.servers
	not startswith(s.url, "https://")
}

# API-04 the refusals the gateway sends are in the contract
refusals(path, op) := secured | limited | sized if {
	secured := {c | some c in ["401", "403"]; not op.security == []}
	limited := {c | some c in ["429"]; startswith(path, "/shipments")}
	sized := {c | some c in ["413"]; op.requestBody}
}

deny contains sprintf("API-04 %s %s: response %s not documented",
	[upper(m), path, code]) if {
	some [path, m, op] in operations
	some code in refusals(path, op)
	not op.responses[code]
}

# API-05 every string a client sends has a maximum length
deny contains sprintf("API-05 %s %s: string %s has no maxLength",
	[upper(m), path, concat(".", p)]) if {
	some [path, m, op] in operations
	some media in op.requestBody.content
	walk(media.schema, [p, v])
	v.type == "string"
	not v.maxLength
}
