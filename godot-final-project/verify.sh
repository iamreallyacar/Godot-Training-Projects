#!/bin/bash
# Single deterministic verification gate: strict GDScript check + full headless gdUnit4 suite.
set -euo pipefail
cd "$(dirname "$0")"

bash ./check_scripts.sh
bash ./run_tests.sh
