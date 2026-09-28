# oscal

A compliance-trestle 5.1.0 workspace (`trestle.sh`, a pinned local image; `trestle init`).
- `catalogs/nist-800-53/` - trestle's import of `controls/data/catalog-5.2.0.json`; git-ignored.
- `component-definitions/kestrel/component-definition.json` - written by `compdef.sh` from
  `controls/register.yaml` (one component per `where`), `controls/matrix.yaml` (one implemented
  requirement per id) and `controls/params.yaml` (parameter values). Never edit it by hand.
- `validate.sh` - trestle's schema validation. `check.sh` - what the schema cannot see: every
  control-id in the catalogue, every register control present, components missing from the C4 model
  listed as OPEN.
