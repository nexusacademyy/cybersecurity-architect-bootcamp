# exceptions

The exception register - Kestrel Freight (fictional).

- `register.yaml` - one entry per exception, wherever its suppression lives:
  scanners/decisions.yaml, supply-chain/grype.yaml, coverage/map.yaml,
  ot/model.yaml and accepted risks in risk/register.yaml.
- Each entry: the ROLE that answers for it, who accepted it (a risk owner,
  never the proposer), the compensating control, the expiry, what reopens it.
- `sh checks/exceptions.sh` - fails on a missing entry, a team where a role
  belongs, a date the source does not share, and on every expired entry.
- `sh checks/exceptions.sh find` - every suppression the check can see.
- Expired = gone. A renewal is a new decision with a new review, not an
  edited date. The review checklist (RV07) runs this check.
