#!/bin/bash
# Formats and checks all the Swift code.

set -euo pipefail
cd "$(dirname "$0")/.."

swiftformat .
swiftlint lint --strict