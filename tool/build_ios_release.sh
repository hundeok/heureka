#!/usr/bin/env bash
set -euo pipefail

# HEUREKA Production iOS Release Builder & Optional TestFlight Uploader (Pass 13)
# Uses only the public Supabase Publishable Key (never service_role or Gemini keys).
#
# Usage:
#   ./tool/build_ios_release.sh            # Build signed Release Archive + local IPA
#   ./tool/build_ios_release.sh --upload   # Build and upload directly to TestFlight

SUPABASE_URL="${HEUREKA_SUPABASE_URL:-https://gdgukbsomzavajjhdmkg.supabase.co}"
SUPABASE_PUBLISHABLE_KEY="${HEUREKA_SUPABASE_PUBLISHABLE_KEY:-sb_publishable_CfpQ9U7q4gTMkHibT8vnQQ_gSU7zuTh}"
UPLOAD=false

if [[ "${1:-}" == "--upload" ]]; then
  UPLOAD=true
fi

echo "Building HEUREKA signed Release IPA (ap-northeast-2 Seoul live backend)..."
flutter build ipa --release \
  --export-options-plist=ios/ExportOptions.plist \
  --dart-define="HEUREKA_SUPABASE_URL=${SUPABASE_URL}" \
  --dart-define="HEUREKA_SUPABASE_PUBLISHABLE_KEY=${SUPABASE_PUBLISHABLE_KEY}"

echo ""
echo "✓ Archive ready at: build/ios/archive/Runner.xcarchive"
echo "✓ IPA ready at:     build/ios/ipa/heureka.ipa"

if [[ "${UPLOAD}" == "true" ]]; then
  TMP_PLIST="$(mktemp /tmp/heureka_upload_options.XXXXXX.plist)"
  trap 'rm -f "${TMP_PLIST}"' EXIT
  sed 's|<key>method</key>|<key>destination</key>\n\t<string>upload</string>\n\t<key>method</key>|' \
    ios/ExportOptions.plist > "${TMP_PLIST}"

  echo ""
  echo "Uploading build/ios/archive/Runner.xcarchive to App Store Connect / TestFlight..."
  xcodebuild -exportArchive \
    -archivePath build/ios/archive/Runner.xcarchive \
    -exportOptionsPlist "${TMP_PLIST}" \
    -exportPath /tmp/heureka_upload_out \
    -allowProvisioningUpdates
  echo "✓ TestFlight upload complete!"
fi
