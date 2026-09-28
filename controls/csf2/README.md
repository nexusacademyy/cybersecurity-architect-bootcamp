# controls/csf2

Kestrel's controls against NIST CSF 2.0 outcomes (Section 21).
- `sources.conf`, `fetch.sh` - the CSF 2.0 Core from NIST's CPRT (JSON, sha256-pinned) and the CSF 2.0
  Reference Tool export with informative references (generated per download, so NOT pinned); `data/`
  is git-ignored.
- `import.py` -> `sp800-53-5.2.0.csv` - only NIST's SP 800-53 Rev.5 5.2.0 references; every other
  source dropped, the SCF on purpose (its licence forbids derived mappings). The csv IS the pin.
- `mapping.yaml` - the reviewed mapping: candidates come through `controls/matrix.yaml`; anything
  else needs a `because`. Checked by `checks/csf2.sh`; `table.md` is generated, never edited.
- This maps CONTROLS. It is not a CSF profile: governance evidence (risk owners, decision records)
  is not mapped here.
