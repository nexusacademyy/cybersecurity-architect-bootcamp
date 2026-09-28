# ai/policy/mask.rego - what OPA's decision log must not keep (ADR-0035).
# A new delivery address is personal data: the decision is logged, the address is not.
package system.log

import rego.v1

mask contains "/input/args/new_address"
