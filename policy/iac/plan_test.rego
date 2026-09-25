# One clean planned bucket, then one change per rule that must make
# exactly that rule fire.
package kestrel.plan_test

import data.kestrel.plan

on := {"block_public_acls": true, "block_public_policy": true, "ignore_public_acls": true, "restrict_public_buckets": true}

rc(t, after) := {"type": t, "address": sprintf("module.a.%s.this", [t]), "module_address": "module.a", "change": {"after": after}}

bucket := rc("aws_s3_bucket", {"tags": {"classification": "confidential", "owner": "platform-team"}})

good := [bucket, rc("aws_s3_bucket_public_access_block", on), rc("aws_s3_bucket_server_side_encryption_configuration", {})]

only(id, changes) if {
	d := plan.deny with input as {"resource_changes": changes}
	count(d) == 1
	some m in d
	startswith(m, id)
}

test_good_plan_is_clean if count(plan.deny) == 0 with input as {"resource_changes": good}

test_no_access_block if only("PLAN01", [good[0], good[2]])

test_setting_off if only("PLAN01", [good[0], rc("aws_s3_bucket_public_access_block", object.union(on, {"restrict_public_buckets": false})), good[2]])

test_no_encryption if only("PLAN02", [good[0], good[1]])

test_bad_classification if only("PLAN03", [rc("aws_s3_bucket", {"tags": {"classification": "secret", "owner": "platform-team"}}), good[1], good[2]])

test_no_tags if count(plan.deny) == 2 with input as {"resource_changes": [rc("aws_s3_bucket", {"tags": null}), good[1], good[2]]}
