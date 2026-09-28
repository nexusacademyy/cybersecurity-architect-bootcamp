# Kestrel's service control policies (cloud/scps/) checked against the
# organisation (cloud/org.yaml) and the infrastructure code (iac/envs/).
# Facts from the AWS Organizations user guide, read 2026-09-28.
package kestrel.scp

files := {f.path: f.contents | some f in input}

org := files["cloud/org.yaml"]

docs := {p: d | some p, d in files; startswith(p, "cloud/scps/")}

name(p) := trim_suffix(trim_prefix(p, "cloud/scps/"), ".json")

members := {a | some a, _ in org.accounts; a != org.management_account}

ou_of(a) := [ou | some ou, m in org.ous; a in m][0]

reaches(scp, a) if "root" in org.scps[scp].attach

reaches(scp, a) if ou_of(a) in org.scps[scp].attach

reaches(scp, a) if a in org.scps[scp].attach

# SCP01 an SCP never grants ("No permissions are granted by an SCP").
deny contains msg if {
	some p, d in docs
	some s in d.Statement
	s.Effect != "Deny"
	msg := sprintf("SCP01 %s: %s statement %s - an SCP never grants", [name(p), s.Effect, s.Sid])
}

# SCP02 nothing attached to the management account: SCPs do not apply there.
deny contains msg if {
	some scp, x in org.scps
	org.management_account in x.attach
	msg := sprintf("SCP02 %s attached to %s - SCPs do not apply there", [scp, org.management_account])
}

# SCP03 every file is named in org.yaml, and every name has its file.
deny contains msg if {
	some p, _ in docs
	not org.scps[name(p)]
	msg := sprintf("SCP03 %s is attached nowhere", [p])
}

deny contains msg if {
	some scp, x in org.scps
	not docs[x.file]
	msg := sprintf("SCP03 %s: no file %s", [scp, x.file])
}

# SCP04 every member account is reached by every SCP marked for all.
everywhere := {"deny-leave-org", "protect-security-services"}

deny contains msg if {
	some scp in everywhere
	some a in members
	not reaches(scp, a)
	msg := sprintf("SCP04 %s does not reach %s", [scp, a])
}

# SCP05 every account that runs a workload is inside the region guard.
deny contains msg if {
	some a in members
	org.accounts[a].workloads
	not reaches("region-guard", a)
	msg := sprintf("SCP05 %s runs workloads outside the region guard", [a])
}

# SCP06 every region the infrastructure code deploys to is allowed.
allowed contains r if {
	some s in docs["cloud/scps/region-guard.json"].Statement
	some r in s.Condition.StringNotEquals["aws:RequestedRegion"]
}

deny contains msg if {
	some p, f in files
	startswith(p, "iac/envs/")
	some prov in f.provider.aws
	not prov.region in allowed
	msg := sprintf("SCP06 %s deploys to %s, outside the region guard", [p, prov.region])
}
