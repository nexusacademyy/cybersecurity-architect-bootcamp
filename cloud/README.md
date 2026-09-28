# cloud

Kestrel Freight's cloud organisation, written as DATA and checked by policy.
Kestrel Freight is FICTIONAL. Nothing here was exported from a cloud, and
no cloud account was created, read or changed to build it.

- `org.yaml` - management account, organisational units (OUs), accounts,
  who owns each, what runs where, which account administers each security
  service, and where each security log lands. AWS Organizations terms.
- The rules: `../policy/cloud/sra.rego` (package `kestrel.cloud`), checked
  against the AWS Security Reference Architecture account layout; tests in
  `../policy/cloud/sra_test.rego`.
- `scps/` - the organisation's guardrails as service control policies:
  deny-list, adapted from aws-samples/service-control-policy-examples (MIT-0,
  commit 088df0b). Attached in `org.yaml`; rules `../policy/cloud/scp.rego`
  (SCP01-SCP06), ADR-0039.
- `sh checks/cloud.sh` - the organisation, then the SCPs against the
  organisation and `iac/envs/`, then every rule's tests under both engines.

## Open
- This file is a design. Whether the real organisation matches it is a
  question for the cloud's own inventory and config rules, which this
  course cannot record (Section 11, "Consoles We Cannot Record").
- The SCPs are never attached here. Their real effect is proven only in a
  test organisation or OU, which this course cannot record.
