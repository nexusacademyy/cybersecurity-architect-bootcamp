# Kestrel's rules on the PLAN (tofu show -json): the module expanded and
# the values resolved. Join key = module address; a bucket's id is not
# known until apply.
package kestrel.plan

teams := {"platform-team", "security-team"} # the owners in cloud/org.yaml

settings := ["block_public_acls", "block_public_policy", "ignore_public_acls", "restrict_public_buckets"]

buckets := [r | some r in input.resource_changes; r.type == "aws_s3_bucket"; r.change.after]

same(t, b) := [r | some r in input.resource_changes; r.type == t; r.module_address == b.module_address]

# PLAN01 every bucket has a public access block with all four settings on.
deny contains msg if {
	some b in buckets
	count(same("aws_s3_bucket_public_access_block", b)) == 0
	msg := sprintf("PLAN01 %s has no public access block", [b.address])
}

deny contains msg if {
	some b in buckets
	some p in same("aws_s3_bucket_public_access_block", b)
	some s in settings
	object.get(p.change.after, s, false) != true
	msg := sprintf("PLAN01 %s: %s off", [trim_prefix(b.module_address, "module."), s])
}

# PLAN02 every bucket has server-side encryption configured.
deny contains msg if {
	some b in buckets
	count(same("aws_s3_bucket_server_side_encryption_configuration", b)) == 0
	msg := sprintf("PLAN02 %s has no encryption configuration", [b.address])
}

# PLAN03 every bucket is tagged with a known classification and team.
deny contains msg if {
	some b in buckets
	tags := {k: v | some k, v in object.get(b.change.after, "tags", {})}
	c := object.get(tags, "classification", "(none)")
	not c in {"internal", "confidential"}
	msg := sprintf("PLAN03 %s classification %v", [b.address, c])
}

deny contains msg if {
	some b in buckets
	tags := {k: v | some k, v in object.get(b.change.after, "tags", {})}
	owner := object.get(tags, "owner", "(none)")
	not owner in teams
	msg := sprintf("PLAN03 %s owner %v is not a Kestrel team", [b.address, owner])
}

# PLAN04 a confidential bucket is encrypted with its own customer managed
# key, and that key rotates (D01, Section 15).
confidential(b) if b.change.after.tags.classification == "confidential"

deny contains msg if {
	some b in buckets
	confidential(b)
	some e in same("aws_s3_bucket_server_side_encryption_configuration", b)
	some r in e.change.after.rule
	some d in r.apply_server_side_encryption_by_default
	d.sse_algorithm != "aws:kms"
	msg := sprintf("PLAN04 %s: confidential, encrypted with %s", [trim_prefix(b.module_address, "module."), d.sse_algorithm])
}

deny contains msg if {
	some b in buckets
	confidential(b)
	count([k | some k in same("aws_kms_key", b); k.change.after.enable_key_rotation == true]) == 0
	msg := sprintf("PLAN04 %s: confidential, no rotating key of its own", [trim_prefix(b.module_address, "module.")])
}
