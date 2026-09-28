# Tests for the OT rules: one clean model, then one change per rule that
# must make exactly that rule fire.
package kestrel.ot_test

import data.kestrel.ot

z(k) := {"kind": k, "owner": "o", "sl_target": 2, "sl_achieved": 2}

k1 := {"id": "K1", "from": "it", "to": "dmz", "opened_by": "it", "logged": true, "owner": "o", "isolate": "o"}

k2 := {"id": "K2", "from": "dmz", "to": "ctl", "opened_by": "ctl", "logged": true, "owner": "o", "isolate": "o"}

good := {
	"zones": {"it": z("enterprise"), "dmz": z("boundary"), "ctl": z("control"), "sis": z("safety")},
	"conduits": [k1, k2],
}

denials(m) := d if {
	d := ot.deny with input as m
}

fires(id, m) if {
	some msg in denials(m)
	startswith(msg, id)
}

plus(c) := object.union(good, {"conduits": [k1, k2, c]})

low_ctl(extra) := object.union(good, {"zones": {"ctl": object.union({"sl_achieved": 1}, extra)}})

test_good_model_is_clean if count(denials(good)) == 0

test_ot01_undeclared_zone if fires("OT01", plus(object.union(k1, {"to": "nowhere"})))

test_ot02_enterprise_to_control if fires("OT02", plus(object.union(k2, {"from": "it"})))

test_ot03_opened_from_outside if fires("OT03", plus(object.union(k2, {"opened_by": "dmz"})))

test_ot04_safety_touched if fires("OT04", plus(object.union(k2, {"from": "ctl", "to": "sis"})))

test_ot05_not_logged if fires("OT05", plus(object.union(k1, {"logged": false})))

test_ot06_no_isolation if fires("OT06", plus(json.remove(k2, ["isolate"])))

test_ot07_gap_not_recorded if fires("OT07", low_ctl({}))

test_ot07_gap_recorded_is_clean if count(denials(low_ctl({"gap": {"owner": "o", "until": "2100-01-01"}}))) == 0

test_ot07_gap_expired if fires("OT07", low_ctl({"gap": {"owner": "o", "until": "2000-01-01"}}))
