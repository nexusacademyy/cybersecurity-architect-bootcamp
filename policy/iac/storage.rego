# Kestrel's organisation rules for an environment's OpenTofu source,
# read as Conftest parses it (--parser hcl2). Kestrel's own rules.
package kestrel.iac

storage := "../../modules/kestrel-storage"

teams := {"platform-team", "security-team"} # the owners in cloud/org.yaml

# IAC01 buckets are built through the storage module, never raw.
deny contains msg if {
	some name, _ in object.get(input, ["resource", "aws_s3_bucket"], {})
	msg := sprintf("IAC01 raw bucket %s: use the storage module", [name])
}

# IAC02 modules come from this repository, not from anywhere else.
deny contains msg if {
	some name, calls in object.get(input, "module", {})
	some call in calls
	not startswith(call.source, "../../modules/")
	msg := sprintf("IAC02 module %s comes from %s", [name, call.source])
}

# IAC03 every storage call is owned by a team that exists.
deny contains msg if {
	some name, calls in object.get(input, "module", {})
	some call in calls
	call.source == storage
	owner := object.get(call, "owner", "(none)")
	not owner in teams
	msg := sprintf("IAC03 module %s owner %v is not a Kestrel team", [name, owner])
}

# IAC04 the AWS provider version is constrained.
deny contains msg if {
	some t in object.get(input, "terraform", [])
	some p in t.required_providers
	not p.aws.version
	msg := "IAC04 the aws provider has no version constraint"
}
