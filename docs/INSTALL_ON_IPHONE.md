# تثبيت Drive Browser على الآيفون

## Bundles
- Bundle ID: `drivebrowser.vorqia.net`
- Team ID: `64AZT8P9AS`
- Profile: `DriveBrowser Dev`

## أضف GitHub Actions Secrets
افتح: https://github.com/anasali9526-a11y/Ali/settings/secrets/actions

أضف 4 أسرار (القيم يرسلها الوكيل بشكل خاص):
1. APPLE_TEAM_ID
2. APPLE_CERTIFICATE_PASSWORD
3. APPLE_CERTIFICATE_BASE64
4. APPLE_PROVISIONING_PROFILE_BASE64

ثم: Actions → Signed IPA (device install) → Run workflow

حمّل Artifact: DriveBrowser-ipa
