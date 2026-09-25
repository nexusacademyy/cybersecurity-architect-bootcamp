# What the decision log must NOT keep, and what it must. OPA applies these
# rules to every decision log record before it is written.
package system.log

import data.kestrel.authz

# The bearer token is a credential: never write it to a log.
mask contains "/input/attributes/request/http/headers/authorization"

# Keep who was asking, from the verified token, before the token is dropped.
mask contains {"op": "upsert", "path": "/input/subject", "value": s} if {
	s := authz.subject with input as input.input
}
