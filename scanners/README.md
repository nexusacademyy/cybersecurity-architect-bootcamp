# scanners

Scanner configs and reasoned decisions about their findings. Scanners run
on this repository's own IaC only (`iac/`). Raw JSON lands in `out/`
(not committed).

## Checkov 3.3.19 on draft 1 of kestrel-storage (both buckets)

| Check       | Says                            | Kestrel decision            |
|-------------|---------------------------------|-----------------------------|
| CKV2_AWS_6  | no public access block          | FIX in module draft 2       |
| CKV_AWS_145 | not KMS-encrypted by default    | open - decide in Section 12 |
| CKV_AWS_18  | no access logging               | open - decide in Section 12 |
| CKV_AWS_144 | no cross-region replication     | open - decide in Section 12 |
| CKV2_AWS_61 | no lifecycle configuration      | open - decide in Section 12 |
| CKV2_AWS_62 | no event notifications          | open - decide in Section 12 |

A finding is not a decision. Open lines are decided, with reasons, in the
suppressions lab - never silenced by a flag on the command line.

## Trivy 0.74.0 on draft 2 (checks bundle pinned in the cache)

| Trivy    | Severity | Says                    | Same gap in Checkov |
|----------|----------|-------------------------|---------------------|
| AWS-0089 | LOW      | bucket logging          | CKV_AWS_18          |
| AWS-0132 | HIGH     | customer managed keys   | CKV_AWS_145         |

Severity is the scanner's opinion. Kestrel's is in `risk/register.yaml`.
Checkov alone flags replication, lifecycle and event notifications.
