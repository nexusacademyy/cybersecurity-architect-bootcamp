# The cloud organisation checked against the AWS SRA account layout.
# Source: AWS Security Reference Architecture, read 2026-09-25.
package kestrel.cloud

mgmt := input.management_account

security_services := {"guardduty", "security-hub", "config"}

# ORG01 SCPs do not apply in the management account:
# "one reason not to run workloads in this account" (SRA).
deny contains msg if {
	some w in object.get(input.accounts[mgmt], "workloads", [])
	msg := sprintf("ORG01 management account runs workload %s", [w])
}

# ORG02 security services are administered from Security Tooling.
deny contains msg if {
	some svc, acct in input.delegated_admin
	svc in security_services
	acct != "security-tooling"
	msg := sprintf("ORG02 %s is administered from %s", [svc, acct])
}

# ORG03 every security log lands in the Log Archive account.
deny contains msg if {
	some log, acct in input.logs
	acct != "log-archive"
	msg := sprintf("ORG03 %s lands in %s, not log-archive", [log, acct])
}

# ORG04 the Log Archive is a storage sink only (SRA, 2026 update).
deny contains msg if {
	some s in object.get(input.accounts["log-archive"], "services", [])
	s != "log-store"
	msg := sprintf("ORG04 log-archive runs %s; storage only", [s])
}

# ORG05 every member account sits in exactly one OU.
deny contains msg if {
	some name, _ in input.accounts
	name != mgmt
	n := count([ou | some ou, members in input.ous; name in members])
	n != 1
	msg := sprintf("ORG05 %s is in %d OUs, needs exactly one", [name, n])
}

# ORG06 every account has a named owner (Kestrel's own rule).
deny contains msg if {
	some name, a in input.accounts
	not a.owner
	msg := sprintf("ORG06 %s has no owner", [name])
}
