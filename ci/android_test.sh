#!/usr/bin/env bash
# Runs on an Android emulator: add products, restart the app and check that
# the data is still there, edit and delete it, then try the release APK.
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
run_test out/second_run.apk

# The release APK must also start from a clean install. The screen only
# appears after the database has been opened.
adb uninstall "$APP"
adb logcat -c
adb install out/product_barcode_app.apk
adb shell am start -W -n "$APP/.MainActivity"
for _ in $(seq 1 15); do
  sleep 2
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  if adb shell cat /sdcard/ui.xml 2>/dev/null | grep -q "No products yet"; then
    adb exec-out screencap -p > out/release_app.png
    echo "PASSED: release APK"
    exit 0
  fi
done
echo "FAILED: release APK"
adb logcat -d -s flutter:V AndroidRuntime:E
adb exec-out screencap -p > out/failure.png
exit 1
