#!/bin/sh
# scan-all.sh - run the three scanners on iac/ and print one line each.
# Full JSON lands in scanners/out/ for triage.sh to read.
sh scanners/checkov.sh | sed -n 1p
sh scanners/trivy.sh | sed -n '/modules/p'
sh scanners/kics.sh | sed -n 2p
