#!/usr/bin/env bash
# Container build gate: no Dockerfile findings, no critical or high vulnerabilities.
set -euo pipefail

hadolint Dockerfile.hardened

trivy fs --quiet --scanners vuln --severity CRITICAL,HIGH --exit-code 1 requirements.txt
