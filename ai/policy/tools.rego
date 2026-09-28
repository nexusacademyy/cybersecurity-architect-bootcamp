# ai/policy/tools.rego - what the support assistant may do (ADR-0034).
# The model PROPOSES a tool call; this policy DECIDES. Default: deny.
package kestrel.ai.tools

import rego.v1

read_only := {"shipment_status"}

needs_person := {"change_delivery_address"}

default decision := {"allow": false, "reason": "tool not granted to the assistant"}

decision := {"allow": true, "reason": "read-only, caller's own shipment"} if {
	input.tool in read_only
	input.shipment_account == input.account
}

decision := {"allow": false, "reason": "shipment belongs to another account"} if {
	input.tool in read_only
	input.shipment_account != ""
	input.shipment_account != input.account
}

decision := {"allow": false, "reason": "no such shipment"} if {
	input.tool in read_only
	input.shipment_account == ""
}

decision := {"allow": false, "reason": "changes a shipment: a person approves"} if {
	input.tool in needs_person
}
