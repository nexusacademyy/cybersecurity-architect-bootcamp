# ai/policy/tools.rego - what the support assistant may do (ADR-0034).
# The model PROPOSES a tool call; this policy DECIDES. Default: deny.
# The tools switch (ADR-0040) overrides every tool: off = nothing runs.
package kestrel.ai.tools

import rego.v1

read_only := {"shipment_status"}

needs_person := {"change_delivery_address"}

default tool_decision := {"allow": false, "reason": "tool not granted to the assistant"}

tool_decision := {"allow": true, "reason": "read-only, caller's own shipment"} if {
	input.tool in read_only
	input.shipment_account == input.account
}

tool_decision := {"allow": false, "reason": "shipment belongs to another account"} if {
	input.tool in read_only
	input.shipment_account != ""
	input.shipment_account != input.account
}

tool_decision := {"allow": false, "reason": "no such shipment"} if {
	input.tool in read_only
	input.shipment_account == ""
}

tool_decision := {"allow": false, "reason": "changes a shipment: a person approves"} if {
	input.tool in needs_person
}

# ADR-0040: the containment switch. data.switch.tools is set at run time by
# ai/switch.sh; missing means on.
tools_off if data.switch.tools == "off"

decision := {"allow": false, "reason": "tools switched off: incident procedure"} if tools_off

decision := tool_decision if not tools_off
