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
- `sh checks/cloud.sh` - the organisation under Conftest, the rules' tests
  under both engines (ADR-0002).

## Open
- This file is a design. Whether the real organisation matches it is a
  question for the cloud's own inventory and config rules, which this
  course cannot record (Section 11, "Consoles We Cannot Record").
- No service control policies are written here yet (Section 12).
