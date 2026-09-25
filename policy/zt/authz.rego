# The access policy the PEP enforces. Version 1: one rule - health checks.
package kestrel.authz

default decision := {"allowed": false, "http_status": 403, "body": "denied: no rule allows this request\n"}

decision := {"allowed": true} if {
	input.attributes.request.http.method == "GET"
	input.attributes.request.http.path == "/health"
}
