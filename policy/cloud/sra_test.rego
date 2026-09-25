# Tests for the SRA layout rules: one clean organisation, then one
# change per rule that must make exactly that rule fire.
package kestrel.cloud_test

import data.kestrel.cloud

good := {
	"management_account": "m",
	"ous": {"Security": ["security-tooling", "log-archive"], "Workloads": ["app"]},
	"accounts": {
		"m": {"owner": "p"},
		"security-tooling": {"owner": "s"},
		"log-archive": {"owner": "s", "services": ["log-store"]},
		"app": {"owner": "p", "workloads": ["portal"]},
	},
	"delegated_admin": {"guardduty": "security-tooling"},
	"logs": {"org-trail": "log-archive"},
}

denials(org) := d if {
	d := cloud.deny with input as org
}

fires(id, org) if {
	some m in denials(org)
	startswith(m, id)
}

test_good_org_is_clean if count(denials(good)) == 0

test_org01_workload_in_management if fires("ORG01",
	object.union(good, {"accounts": {"m": {"workloads": ["api"]}}}))

test_org02_admin_from_management if fires("ORG02",
	object.union(good, {"delegated_admin": {"guardduty": "m"}}))

test_org03_log_elsewhere if fires("ORG03",
	object.union(good, {"logs": {"vpc-flow": "app"}}))

test_org04_analytics_in_archive if fires("ORG04",
	object.union(good, {"accounts": {"log-archive": {"services": ["log-store", "log-search"]}}}))

test_org05_account_in_no_ou if fires("ORG05",
	object.union(good, {"accounts": {"stray": {"owner": "p"}}}))

test_org06_no_owner if fires("ORG06",
	json.remove(good, ["accounts/app/owner"]))
