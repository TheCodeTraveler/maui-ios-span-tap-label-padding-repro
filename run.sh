#!/usr/bin/env bash
# ./run.sh            build, run on a new simulator, and check all three legs
# ./run.sh measure    build and run only; writes artifacts/results.txt
# ./run.sh check <bug|control|workaround>
set -euo pipefail
cd "$(dirname "$0")"

measure() {
	rm -rf artifacts && mkdir -p artifacts
	dotnet build src/Repro -c Debug -r iossimulator-arm64

	local runtime="${IOS_RUNTIME:-com.apple.CoreSimulator.SimRuntime.iOS-27-2}"
	device=$(xcrun simctl create span-tap-repro com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro "$runtime")
	trap 'xcrun simctl delete "$device"' EXIT
	xcrun simctl bootstatus "$device" -b
	xcrun simctl install "$device" src/Repro/bin/Debug/net11.0-ios/iossimulator-arm64/Repro.app

	TEST_RUNNER_OUT="$PWD/artifacts" xcodebuild test -project uitest/Repro.xcodeproj -scheme ReproUITests \
		-destination "id=$device" -derivedDataPath artifacts/derived > artifacts/xcodebuild.log 2>&1 \
		|| { tail -50 artifacts/xcodebuild.log; exit 1; }
	grep '^RESULT ' artifacts/xcodebuild.log | tee artifacts/results.txt
}

# Every line must be there, so a case that did not run fails the leg
expect() {
	local id=$1 pattern=$2 line
	line=$(grep "^RESULT case=$id " artifacts/results.txt) || { echo "FAIL: no result for $id"; return 1; }
	echo "$line"
	[[ $line =~ $pattern ]] || { echo "FAIL: $id, expected $pattern"; return 1; }
}

check() {
	case $1 in
		bug)
			expect bug-top 'tapsOnText=0/3 .* tapsOnBlank=3/3'
			expect bug-left 'tapsOnText=0/3 .* tapsOnBlank=3/3'
			echo "BUG REPRODUCED: taps on the text do nothing, taps on blank space run the Span's command" ;;
		control | workaround)
			expect "$1-top" 'tapsOnText=3/3'
			expect "$1-left" 'tapsOnText=3/3'
			echo "OK: taps on the text run the Span's command" ;;
		*) echo "unknown leg: $1"; return 1 ;;
	esac
}

case ${1:-all} in
	measure) measure ;;
	check) check "$2" ;;
	all) measure; check bug; check control; check workaround ;;
	*) echo "usage: ./run.sh [measure | check <leg>]"; exit 1 ;;
esac
