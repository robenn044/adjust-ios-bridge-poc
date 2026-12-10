#!/bin/bash
set -x
mkdir -p evidence
adb wait-for-device
adb shell settings put global window_animation_scale 0
adb install -r android-fbmq/app/build/outputs/apk/debug/app-debug.apk
adb logcat -c
adb shell screenrecord --time-limit 40 /sdcard/screen.mp4 &
REC=$!
adb shell am start -n com.example.fbmqpoc/.MainActivity
sleep 35
adb shell screencap -p /sdcard/screen.png
wait $REC
adb pull /sdcard/screen.mp4 evidence/screen.mp4
adb pull /sdcard/screen.png evidence/screen.png
adb logcat -d > evidence/logcat_full.txt
grep -E "Adjust|PoC-Console|ATTACKER" evidence/logcat_full.txt > evidence/logcat_adjust.txt
grep -E "FB pixel event received|Event tracked|Added package|partner_params|PoC-Console|ATTACKER|bridge|token" evidence/logcat_full.txt | head -200 > evidence/logcat_key.txt
cat evidence/logcat_key.txt
