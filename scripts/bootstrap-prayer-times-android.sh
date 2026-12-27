#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="$ROOT_DIR/mobile/prayer_times"
cd "$APP_DIR"

flutter create \
  --platforms=android \
  --org com.marwan \
  --project-name prayertimes \
  --no-pub \
  .

mkdir -p android/app/src/main/kotlin/com/marwan/prayertimes
# Keep the generated scaffold compatible with the locked Android plugins.
# package_info_plus/wakelock_plus require AGP 8.12.1, Kotlin 2.2 and Gradle 8.13.
cp "$APP_DIR/android_template/settings.gradle.kts" android/settings.gradle.kts
cp "$APP_DIR/android_template/gradle/wrapper/gradle-wrapper.properties" \
   android/gradle/wrapper/gradle-wrapper.properties
cp "$APP_DIR/android_template/app/build.gradle.kts" android/app/build.gradle.kts
cp "$APP_DIR/android_template/app/src/main/AndroidManifest.xml" \
  android/app/src/main/AndroidManifest.xml
TEMPLATE_KOTLIN_DIR="$APP_DIR/android_template/app/src/main/kotlin/com/example/prayer_times"
TARGET_KOTLIN_DIR="android/app/src/main/kotlin/com/marwan/prayertimes"
for source in \
  MainActivity \
  AdhanAlarmReceiver \
  AdhanAlarmScheduler \
  AdhanPlaybackService \
  BootReceiver \
  PrayerReminderNotification \
  PrayerReminderReceiver \
  PrayerReminderScheduler \
  PrayerSummaryNotificationManager \
  PrayerSummaryReceiver \
  SilentModeReceiver \
  SilentModeScheduler; do
  sed 's/^package com\.example\.prayer_times$/package com.marwan.prayertimes/' \
    "$TEMPLATE_KOTLIN_DIR/$source.kt" > "$TARGET_KOTLIN_DIR/$source.kt"
done
rm -rf android/app/src/main/kotlin/com/example/prayer_times
# Copy after flutter create so its default Flutter icon cannot replace ours.
cp -R "$APP_DIR/android_template/app/src/main/res/." android/app/src/main/res/
echo "Android project files are ready in $APP_DIR/android."
