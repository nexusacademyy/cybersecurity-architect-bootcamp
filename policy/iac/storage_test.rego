# One clean environment, then one change per rule that must make
# exactly that rule fire. Runs under opa test AND conftest verify.
package kestrel.iac_test

import data.kestrel.iac

call := {"source": "../../modules/kestrel-storage", "owner": "platform-team"}

good := {
	"module": {"docs": [call]},
	"terraform": [{"required_providers": [{"aws": {"version": "~> 6.0"}}]}],
}

only(id, env) if {
	d := iac.deny with input as env
	count(d) == 1
	some m in d
	startswith(m, id)
}

test_good_env_is_clean if count(iac.deny) == 0 with input as good

test_raw_bucket if only("IAC01", object.union(good, {"resource": {"aws_s3_bucket": {"q": [{}]}}}))

test_foreign_module if only("IAC02", {"module": {"x": [{"source": "git::https://example.com/m"}]}})

test_unknown_owner if only("IAC03", {"module": {"docs": [object.union(call, {"owner": "bob"})]}})

test_no_owner if only("IAC03", {"module": {"docs": [object.remove(call, ["owner"])]}})

test_unpinned_provider if only("IAC04", {"terraform": [{"required_providers": [{"aws": {}}]}]})
