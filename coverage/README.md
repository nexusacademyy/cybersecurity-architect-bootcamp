# coverage

Which techniques this design answers, with which controls, and who watches. Kestrel Freight
(fictional). A technique id names the threat a control is FOR; no procedures live here.

| File | What it is |
|---|---|
| `sources.conf` | ATT&CK Enterprise and D3FEND, pinned by release and sha256 |
| `fetch.sh` | downloads them into `data/` (git-ignored), refuses a wrong hash |
| `map.yaml` | one row per technique: why it matters here, preventive evidence, D3FEND ids, detections, owner |

Checked by `checks/coverage.py` (`find <id>`, `tactics`, `detect`, `--today`).

- **COVERED** = something built prevents it AND something built detects it.
- **PARTIAL** = only one of the two is built. Most detections are still `designed`.
- **GAP** = nothing built. Allowed only with an owned, dated record in `gaps:`.
- A "built" detection here is a check someone runs, not yet an alert someone receives.
- When the pinned ATT&CK release moves, re-run the check: ids are revoked and replaced.
