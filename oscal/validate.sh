#!/bin/sh
# validate.sh - trestle's schema validation of one OSCAL file (default: Kestrel's component definition), folded to fit.
sh "$(dirname "$0")/trestle.sh" validate -f "${1:-component-definitions/kestrel/component-definition.json}" > /tmp/validate.out 2>&1; rc=$?
fold -s -w 96 /tmp/validate.out; exit $rc
