# controls

- `register.yaml` - Kestrel's controls, each tracing to a business attribute (Section 3).
- `matrix.yaml` - each control -> the SP 800-53 Rev.5 ids it implements. MODERATE baseline
  (SP 800-53B) as a starting point; an id outside it says why (`added_because`).
- `sources.conf`, `fetch.sh` - NIST OSCAL catalogue + baselines, pinned by commit and sha256;
  `data/` is git-ignored. Checked by `checks/matrix.sh` (Section 20).
- CIS Controls and ISO/IEC 27002 columns are not checked here: we hold no machine-readable
  copy we may redistribute. Add them from your own licensed copy; this check does not vouch.
- `params.yaml` - Kestrel's values for the organization-defined parameters (ODPs) of the matrix's
  ids; unset = still open. Checked by `checks/params.sh` (wrong parameter id, a value that is not
  one of the catalogue's choices). `checks/oscal.py` reads the catalogue as data (`about`, `show`,
  `resolved`, `params`); NIST's resolved MODERATE catalogue is pinned in `sources.conf` (Section 21).
- `csf2/` - the same controls against NIST CSF 2.0 outcomes; see its README (Section 21).
