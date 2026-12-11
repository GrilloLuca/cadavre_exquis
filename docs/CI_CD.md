# CI/CD — GitHub Actions + fastlane

## Workflows (`.github/workflows/`)

| Workflow | Trigger | What it does |
|---|---|---|
| `ci.yml` — **CI** | every pull request | `flutter analyze` + `flutter test` |
| `deploy.yml` — **Deploy beta** | push to `master` (or run manually) | test → **Play internal track** + **TestFlight** |
| `release.yml` — **Release** | manual: Actions ▸ Release ▸ *Run workflow* | promotes internal → **Play production** and/or submits the TestFlight build for **App Store review** (no rebuild) |

Watch runs in the **Actions** tab of the GitHub repo. Build numbers are automatic (latest in store + 1);
the version name comes from `pubspec.yaml` (`version: 1.0.0+1` → `1.0.0`) — bump it for each store release.

## One-time setup

### 1. iOS signing with match (run locally on your Mac)
1. Create an empty **private** GitHub repo for certificates, e.g. `GrilloLuca/ios-certificates`.
2. Create an **App Store Connect API key** (App Store Connect ▸ Users and Access ▸ Integrations ▸ App Store Connect API, role *App Manager*) and download the `.p8`.
3. Generate certs/profiles:
   ```sh
   cd ios
   bundle install
   export MATCH_GIT_URL=https://github.com/GrilloLuca/ios-certificates.git
   export MATCH_PASSWORD='<choose a strong passphrase>'
   export ASC_KEY_ID=... ASC_ISSUER_ID=... ASC_KEY_CONTENT=$(base64 -i AuthKey_XXXX.p8)
   bundle exec fastlane ios certs
   ```
   Xcode can keep automatic signing locally — CI switches to the match profile only during its build.
4. Make sure the app exists in App Store Connect (bundle ID `com.lucagrillo.cadavreexquis`).

### 2. Android
1. Use the upload keystore referenced by `android/key.properties`.
2. The Google Play service account (`android/fastlane/play-store-credentials.json`) needs *Release* permissions on the app.
3. The **first** AAB must be uploaded manually in Play Console. While the app is still a *draft*, add the repo variable `PLAY_RELEASE_STATUS=draft`.

### 3. GitHub secrets (repo ▸ Settings ▸ Secrets and variables ▸ Actions ▸ *New repository secret*)

| Secret | Value |
|---|---|
| `GOOGLE_SERVICES_JSON` | paste contents of `android/app/google-services.json` |
| `GOOGLE_SERVICE_INFO_PLIST` | paste contents of `ios/Runner/GoogleService-Info.plist` |
| `PLAY_STORE_JSON_KEY` | paste contents of the Play service account JSON |
| `ANDROID_KEYSTORE_BASE64` | `base64 -i upload-keystore.jks \| pbcopy` |
| `ANDROID_KEYSTORE_PASSWORD` | keystore password |
| `ANDROID_KEY_ALIAS` | key alias |
| `ANDROID_KEY_PASSWORD` | key password |
| `ASC_KEY_ID` | API key ID |
| `ASC_ISSUER_ID` | issuer ID |
| `ASC_KEY_CONTENT` | `base64 -i AuthKey_XXXX.p8 \| pbcopy` |
| `MATCH_GIT_URL` | HTTPS URL of the certificates repo |
| `MATCH_PASSWORD` | match passphrase |
| `ADMOB_CONFIG_JSON` | AdMob ad unit ids for release builds, as JSON: `{"ADMOB_BANNER_COMPLETE_STORIES_ANDROID": "ca-app-pub-…/…", …}` (names in `docs/ADMOB.md`). The Android and iOS builds fail without it; an id left out means no ad in that spot |
| `MATCH_GIT_TOKEN` | The raw fine-grained PAT (`github_pat_…`) with *Contents: read-only* on the certificates repo. The deploy workflow encodes it into match's Basic auth header itself. |

Optional repo **variables** (same page, *Variables* tab): `PLAY_RELEASE_STATUS` (`draft`/`completed`), `IOS_AUTOMATIC_RELEASE` (`true` = release automatically after approval).

## Running lanes locally
```sh
cd android && bundle exec fastlane android internal     # or: production
cd ios     && bundle exec fastlane ios beta              # or: release, certs
```

## Notes
- Run **Release** for iOS after the TestFlight build has finished processing (usually 10–30 min).
- Cost: free for public repos. Private repos get 2,000 free minutes/month, and macOS minutes count 10×, so an iOS build (~15–20 min) uses ~150–200 of them.
- Flutter is pinned with `flutter-version` in `ci.yml` and `deploy.yml` (both jobs). Raise it in all three places together; Flutter 3.50 and later need Gradle 9.3.1+ in `android/gradle/wrapper/gradle-wrapper.properties` first.
- **Before April 2027:** App Store Connect will only accept builds made with Xcode 27 (iOS 27 SDK) or later (ITMS-90725, first warned on 1.1.11 build 37, built with the iOS 26.2 SDK). The iOS job runs on `macos-15` with `xcode-version: latest-stable`, and Xcode 27 will likely need a newer macOS. Once Xcode 27 is stable, move `runs-on` in `deploy.yml` to the newest macOS runner and check the app on a device.

## Releasing a new version
1. Bump the version name in `pubspec.yaml` in your PR: `patch` (1.0.0 → 1.0.1), `minor` (→ 1.1.0) or `major` (→ 2.0.0).
   Locally: `cd android && bundle exec fastlane android bump type:patch` (edits `pubspec.yaml`, no commit).
   Deploy beta doesn't bump anything: it builds `master` as committed.
2. Merge the PR into `master`: Deploy beta builds it and uploads it to Play internal + TestFlight.
3. Test, then **Actions ▸ Release ▸ Run workflow** to send it to production / App Store review.
