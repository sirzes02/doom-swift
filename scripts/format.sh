#!/bin/bash
# Formats and checks all the Swift code.

set -euo pipefail

# Xcode does not use the PATH of the terminal
export PATH="/opt/homebrew/bin:$PATH"

cd "$(dirname "$0")/.."

swiftformat .
swiftlint lint --strict