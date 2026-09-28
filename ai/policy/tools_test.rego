package kestrel.ai.tools

import rego.v1

own := {"account": "ACC-17", "tool": "shipment_status", "shipment_account": "ACC-17"}

test_own_shipment_allowed if decision.allow with input as own

test_other_account_denied if {
	not decision.allow with input as object.union(own, {"shipment_account": "ACC-44"})
}

test_unknown_shipment_denied if {
	not decision.allow with input as object.union(own, {"shipment_account": ""})
}

test_address_change_needs_a_person if {
	d := decision with input as object.union(own, {"tool": "change_delivery_address"})
	not d.allow
	d.reason == "changes a shipment: a person approves"
}

test_ungranted_tool_denied if {
	not decision.allow with input as object.union(own, {"tool": "issue_refund"})
}

test_no_account_denied if {
	not decision.allow with input as {"tool": "shipment_status", "shipment_account": "ACC-17"}
}

test_switch_off_denies_own_shipment if {
	d := decision with input as own with data.switch.tools as "off"
	not d.allow
	d.reason == "tools switched off: incident procedure"
}

test_switch_on_changes_nothing if decision.allow with input as own with data.switch.tools as "on"
