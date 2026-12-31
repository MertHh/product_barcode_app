#!/usr/bin/env bash
# Runs on an Android emulator: add products, restart as the release app,
# then check that the data is still there, edit it and delete it.
set -euo pipefail
APP=com.bim493.product_barcode_app

run_test() {
  adb logcat -c
  adb install -r "$1"
  adb shell am start -W -n "$APP/.MainActivity"
  for _ in $(seq 1 150); do
    log=$(adb logcat -d -s flutter:V AndroidRuntime:E)
    if grep -q "All tests passed" <<<"$log"; then
      echo "PASSED: $1"
      adb shell am force-stop "$APP"
      return
    fi
    if grep -qE "Some tests failed|FATAL EXCEPTION" <<<"$log"; then break; fi
    sleep 2
  done
  echo "FAILED: $1"
  adb logcat -d -s flutter:V AndroidRuntime:E
  adb exec-out screencap -p > out/failure.png
  exit 1
}

run_test out/first_run.apk

# The release APK must start and show the saved products.
adb logcat -c
adb install -r out/product_barcode_app.apk
adb shell am start -W -n "$APP/.MainActivity"
sleep 10
adb exec-out screencap -p > out/release_app.png
adb shell pidof "$APP" || { adb logcat -d -s flutter:V AndroidRuntime:E; exit 1; }
adb shell am force-stop "$APP"

run_test out/second_run.apk
