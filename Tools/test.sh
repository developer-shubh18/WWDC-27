#!/bin/bash
# Usage: Tools/test.sh unit|ui|all [only-testing-id]
# Set HEATSIGNAL_DESTINATION to test on another simulator. One that is already
# running is much faster than starting a second.
set -euo pipefail
cd "$(dirname "$0")/.."

case "${1:-}" in
  unit) target=HeatSignalTests ;;
  ui) target=HeatSignalUITests ;;
  all) target= ;;
  *) echo "Usage: Tools/test.sh unit|ui|all [only-testing-id]" >&2; exit 64 ;;
esac

common=(-project HeatSignal.xcodeproj -scheme HeatSignal -derivedDataPath build
        -destination "${HEATSIGNAL_DESTINATION:-platform=iOS Simulator,OS=27.3,name=iPhone 17e}")
filter='error:|warning: |✘|passed after|passed \(|failed \(|\*\* TEST|Executed'

# pipefail keeps xcodebuild's own exit status.
xcodebuild build-for-testing "${common[@]}" -quiet
only="${2:-$target}"
xcodebuild test-without-building "${common[@]}" ${only:+-only-testing:"$only"} 2>&1 | grep --line-buffered -E "$filter"
