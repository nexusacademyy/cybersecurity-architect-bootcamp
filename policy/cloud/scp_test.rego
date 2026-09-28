package kestrel.scp_test

import data.kestrel.scp

org := {"management_account": "m", "ous": {"W": ["a"]},
	"accounts": {"m": {"owner": "t"}, "a": {"owner": "t", "workloads": ["x"]}},
	"scps": {"deny-leave-org": {"file": "cloud/scps/deny-leave-org.json", "attach": ["root"]},
		"protect-security-services": {"file": "cloud/scps/protect-security-services.json", "attach": ["root"]},
		"region-guard": {"file": "cloud/scps/region-guard.json", "attach": ["W"]}}}

deny_all := {"Statement": [{"Sid": "D", "Effect": "Deny", "Action": ["x:*"]}]}

guard(r) := {"Statement": [{"Sid": "R", "Effect": "Deny",
	"Condition": {"StringNotEquals": {"aws:RequestedRegion": r}}}]}

good := [
	{"path": "cloud/org.yaml", "contents": org},
	{"path": "cloud/scps/deny-leave-org.json", "contents": deny_all},
	{"path": "cloud/scps/protect-security-services.json", "contents": deny_all},
	{"path": "cloud/scps/region-guard.json", "contents": guard(["eu-west-2"])},
	{"path": "iac/envs/prod/main.tf", "contents": {"provider": {"aws": [{"region": "eu-west-2"}]}}},
]

swap(p, c) := array.concat([{"path": p, "contents": c}], [f | some f in good; f.path != p])

test_good_passes if count(scp.deny) == 0 with input as good

test_allow_statement_refused if {
	bad := {"Statement": [{"Sid": "G", "Effect": "Allow", "Action": ["s3:*"]}]}
	some m in scp.deny with input as swap("cloud/scps/deny-leave-org.json", bad)
	startswith(m, "SCP01")
}

test_management_attach_refused if {
	o := json.patch(org, [{"op": "replace", "path": "/scps/region-guard/attach", "value": ["W", "m"]}])
	some m in scp.deny with input as swap("cloud/org.yaml", o)
	startswith(m, "SCP02")
}

test_orphan_file_refused if {
	some m in scp.deny with input as array.concat(good, [{"path": "cloud/scps/extra.json", "contents": deny_all}])
	startswith(m, "SCP03")
}

test_unreached_account_refused if {
	o := json.patch(org, [{"op": "replace", "path": "/scps/deny-leave-org/attach", "value": ["X"]}])
	some m in scp.deny with input as swap("cloud/org.yaml", o)
	m == "SCP04 deny-leave-org does not reach a"
}

test_workload_outside_region_guard_refused if {
	o := json.patch(org, [{"op": "replace", "path": "/scps/region-guard/attach", "value": ["X"]}])
	some m in scp.deny with input as swap("cloud/org.yaml", o)
	m == "SCP05 a runs workloads outside the region guard"
}

test_region_outside_guard_refused if {
	some m in scp.deny with input as swap("cloud/scps/region-guard.json", guard(["eu-west-1"]))
	m == "SCP06 iac/envs/prod/main.tf deploys to eu-west-2, outside the region guard"
}
