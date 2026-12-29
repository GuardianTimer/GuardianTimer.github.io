#!/bin/zsh
# Erzeugt alle Bilder der Website neu, Deutsch und Englisch. Dauert etwa sieben Minuten.
# Aufruf: tools/aufnahmen/aufnahmen.sh <App-Projekt> [Arbeitsordner]
# Legt zwei eigene Simulatoren an und löscht sie am Ende wieder. Vorhandene Geräte bleiben unberührt.
set -eu
here=${0:A:h}; project=${1:A}; mkdir -p ${2:-${TMPDIR:-/tmp}/guardian-aufnahmen}; work=${${2:-${TMPDIR:-/tmp}/guardian-aufnahmen}:A}
id=de.MagniModi.GuardianTimer
runtime=${RUNTIME:-com.apple.CoreSimulator.SimRuntime.iOS-18-6}
python3 $here/testkopie.py $project $work
xcodebuild build-for-testing -project $work/app/GuardianTimer.xcodeproj -scheme GuardianTimer -destination "generic/platform=iOS Simulator" -derivedDataPath $work/build > $work/build.log 2>&1 || { tail -20 $work/build.log; exit 1 }

one() {
  local lang=$1 region=$2 u failed=0
  u=$(xcrun simctl create "Website-$lang" com.apple.CoreSimulator.SimDeviceType.iPhone-16-Pro-Max $runtime)
  trap "xcrun simctl shutdown $u 2>/dev/null; xcrun simctl delete $u" EXIT
  xcrun simctl boot $u; xcrun simctl bootstatus $u > /dev/null
  xcrun simctl spawn $u defaults write -g AppleLanguages -array $lang
  xcrun simctl spawn $u defaults write -g AppleLocale $region
  xcrun simctl shutdown $u; xcrun simctl boot $u; xcrun simctl bootstatus $u > /dev/null
  xcrun simctl location $u set 52.52,13.405
  xcrun simctl status_bar $u override --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3 --operatorName ""
  xcrun simctl install $u $work/build/Build/Products/Debug-iphonesimulator/GuardianTimer.app
  xcrun simctl privacy $u grant location $id
  for t in test1Screens test2LiveActivityAndWidgets test3Overdue; do
    xcodebuild test-without-building -project $work/app/GuardianTimer.xcodeproj -scheme GuardianTimer -destination "platform=iOS Simulator,id=$u" \
      -derivedDataPath $work/build -only-testing:GuardianTimerUITests/SiteShots/$t -parallel-testing-enabled NO > $work/$lang-$t.log 2>&1 && echo "$lang $t ok" || { echo "$lang $t FEHLER, siehe $work/$lang-$t.log"; failed=1 }
  done
  return $failed
}
( one de de_DE ) & a=$!
( one en en_US ) & b=$!
ok=0; wait $a || ok=1; wait $b || ok=1
[ $ok = 0 ] || exit 1
python3 $here/bilder.py $work
