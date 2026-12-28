## 5.5.0

**Changed**

- Android SDK bumped to `io.linkrunner:android-sdk:5.5.0` and iOS SDK to `LinkrunnerKit` 5.5.0. `device_data` now carries build facts (debuggable flag, installer, emulator, App Store environment) so Linkrunner can tell a local or test build from a store install. Every value comes from the OS and none identifies the device or user.
- No API changes.

## 5.4.0

**Changed**

- Android SDK bumped to `io.linkrunner:android-sdk:5.4.0` and iOS SDK to `LinkrunnerKit` 5.4.0:
  - `init` is sent once per app open. An `init` called while the app is in the background (a push, a background job) waits in memory and is sent when the app is opened. The first `init` after an install is always sent right away. App opens, active users and retention will be lower for apps that receive many pushes, because pushes were counted as app opens before.
  - Every request also sends the project token and install id as headers, `X-LR-Project-Token` and `X-LR-Install-Id`. Request bodies and signatures are unchanged.
  - Android: requests share one connection while it is open, instead of making a new one each time.
  - Android: plain events are also sent by the background job, so they no longer wait for the next app open.
  - Events that are already waiting are sent together, up to 50 in one request, for example after being offline or when an app tracks several at once. An event that is waiting alone is sent right away as before.
  - Events and payments carry the time the app tracked them and the time they are sent, so one that is sent late can be dated correctly once the server reads them.
  - A failed request is tried again after a random wait of up to 30 seconds, doubling up to 5 minutes, instead of every device coming back after 1 second. `Retry-After` from the server is followed.
  - Every event gets an `event_id` when you don't pass one, so an event that is sent twice is counted once.
  - `setUserData` and `setAdditionalData` skip data the server already has. They are sent again when something changed, after `signup` or a deep link, and once 24 hours have passed. In the first 24 hours after install every call is sent.
  - `setPushToken` skips a push token the server already has, or that is already waiting to be sent. It is sent again when the push token, project token or install id changes, and once 7 days have passed since it was last sent.
  - `getAttributionData` returns the answer saved on the device when the app is in the background, and once an answer was received 24 hours or more after install. With nothing saved it asks the server, as before.

**Fixed**

- `trackEvent`, `signup`, `setUserData`, `setCustomerUserId`, `setAdditionalData`, `setPushToken`, `capturePayment` and `removePayment` called before `init` are kept in memory and sent after it. Before, they were rejected on iOS, and on Android they waited 10 seconds and failed.
- Requests saved for one project are never sent to another. After `init` with a different token they wait on the device until that project is used again, for up to 7 days.
- iOS: the same calls made while `init` is still running are no longer rejected with `NOT_INITIALIZED`.

Run a native rebuild after upgrading.

## 5.3.3

**Fixed**

- Android SDK bumped to `io.linkrunner:android-sdk:5.3.1`. The Play install referrer is no longer read on the main thread. The SDK called `getInstallReferrer()`, a blocking binder call to the Play Store, inside a callback that Android delivers on the main thread. On devices where the Play Store answered slowly this blocked the UI thread during `init` and caused ANRs ("Input dispatching timed out", "Slow Binder call" in `BaseProxy`). The call now runs on a background thread. No app changes needed.
- iOS is unchanged (`LinkrunnerKit` 5.3.2).

## 5.3.2

**Fixed**

- iOS: the bundled `LinkrunnerKit` is now 5.3.2, which fixes the App Store Connect rejection ITMS-91064 ("NSPrivacyTracking must be true if NSPrivacyTrackingDomains isn't empty") seen on builds with 5.3.1. The SDK's privacy manifest now sets `NSPrivacyTracking` to `false` with no tracking domains. Collected data types are unchanged, and the IDFA is still read only after ATT is authorised. Run `pod install` after upgrading.
- iOS: the iOS SDK is now bundled with the plugin, so installs no longer need CocoaPods trunk (read-only since 2 December 2026) and always ship the 5.3.2 privacy manifest. No app changes needed.
- iOS: the plugin now supports Swift Package Manager. With SPM on (Flutter 3.44 and later), it pulls `LinkrunnerKit` 5.3.2 from https://github.com/linkrunner-labs/linkrunner-ios. CocoaPods keeps working as before.
- Android is unchanged (`io.linkrunner:android-sdk:5.3.0`).

## 5.3.1

**Added**

- iOS: the bundled `LinkrunnerKit` is now 5.3.1, which ships a privacy manifest (`PrivacyInfo.xcprivacy`). Xcode's privacy report for your app now lists Linkrunner's collected data types and its `UserDefaults` use, so you no longer need to declare them by hand. Run `pod install` after upgrading.
- Android is unchanged (`io.linkrunner:android-sdk:5.3.0`).

## 5.3.0

**Changed**

- Bundles native Android SDK `io.linkrunner:android-sdk:5.3.0` and iOS SDK `LinkrunnerKit 5.3.0`. Requests are saved to an on-device queue and sent in order while the app runs, so they survive the app being killed or going offline. On Android this replaces one WorkManager job per call, which could start the app in the background and cause ANRs. Run a clean native build after upgrading.

**Fixed**

- Android: a tracked event or payment keeps the user id from when it was tracked, so events still waiting to be sent are no longer sent under a user who signed in later.
- Android: sending no longer slows to about 1 request every 2 seconds while the app's main thread is busy.
- Release builds no longer write the project token or user details (name, email, phone) to logcat or the console. The native SDKs log only when debug is on, and mask those values even then.
- The Android plugin no longer logs the full init response, which included attribution and deep link data.

## 5.2.0

**Added**

- The SDK now reads the Meta (Facebook) SDK's anonymous ID when your app bundles the Meta SDK (for example through `facebook_app_events`), and sends it with `init`, `signup`, `trackEvent` and `capturePayment`. The backend forwards it to Meta as `anon_id`, so Meta can match the events Linkrunner sends to the device its own SDK already knows. No app code changes and no new dependency: apps without the Meta SDK send exactly what they sent before.
- The lookup is read only, works in any start-up order, and is skipped while `privacyMode` is on.
- Opt out at build time: `<meta-data android:name="io.linkrunner.sdk.MetaAnonymousIdCollectionEnabled" android:value="false" />` in `AndroidManifest.xml`, and a `LinkrunnerMetaAnonymousIdCollectionEnabled` Boolean set to `NO` in `Info.plist`.
- Requires the bundled native SDKs Android `io.linkrunner:android-sdk:5.2.0` and iOS `LinkrunnerKit 5.2.0`.

## 5.1.0

**Added**

- `privacyMode` init parameter: `LinkRunner().init(token, secretKey, keyId, disableIdfa, debug, privacyMode)`. Pass `true` to stop collecting every device-level identifier. Only the SDK-generated install instance ID identifies the install. Use it for apps directed at children (COPPA, Apple Kids Category, Google Play Families).
  - Android: no GAID, no App Set ID, no Android ID, no local IP, no carrier name and no Meta install referrer.
  - iOS: no IDFA, the ATT prompt is never shown, no IDFV, the device name is replaced by the generic model, no Google ODM and no SKAdNetwork conversion values.
  - Still sent: install instance ID, device metadata (brand, model, OS version, locale, connectivity), the Google Play install referrer on Android and the Apple AdServices token on iOS. Data your app passes through `signup`, `setUserData`, `setPushToken` or `setAdditionalData` is still sent.
  - `true` stays on across launches until you call `init` with `false`. Leaving it out (null) keeps the stored value. Default is off.
  - Trade-off: Google iOS match rates drop, because IDFV is Google's fallback ID. Server-side IP matching still works.
- Requires the bundled native SDKs Android `io.linkrunner:android-sdk:5.1.0` and iOS `LinkrunnerKit 5.1.0`.

## 5.0.0

Payments are now sent with `trackEvent`. `capturePayment` and `removePayment` are deprecated.

**Changed**

- `LinkRunner().trackEvent(eventName:, eventData:, eventId:)` keeps its signature and now also sends payments. When `eventData` has `amount`, `paymentId` and `currency`, the event is sent as a payment named `eventName`. Put `userId` (required; an empty string uses the user saved by `signup` or `setUserData`) and an optional `status` in `eventData` too. Every other key stays as event data.
- `status` takes a `PaymentStatus` value or its name and defaults to `PAYMENT_COMPLETED`. Refund a payment by sending the same `paymentId` with `PaymentStatus.PAYMENT_CANCELLED`.
- The native SDK checks the payment and throws a `PlatformException` before anything is sent when `paymentId` comes without `amount` or `currency`, `amount` is not a number of 0 or more, `paymentId` is blank, `currency` is not 3 letters, `userId` is missing or `status` is not valid.
- `amount` or `currency` without `paymentId` is a normal custom event, exactly as before.
- `PaymentStatus` is exported from `package:linkrunner/main.dart`.
- Requires the bundled native SDKs Android `io.linkrunner:android-sdk:5.0.0` and iOS `LinkrunnerKit 5.0.0`.

**Deprecated**

- `LinkRunner().capturePayment()`, `LinkRunner().removePayment()`, `LRCapturePayment`, `LRRemovePayment` and `PaymentType`. They still work as before on the old endpoint and show a deprecation warning. They will be removed in a future major version.
- `models/lr_capture_payment.dart` re-exports `PaymentStatus`, so existing imports keep working.
- Instead of `removePayment`, send the same `paymentId` with `PaymentStatus.PAYMENT_CANCELLED` through `trackEvent`.

**Migration**

Before:

```dart
await LinkRunner().capturePayment(
  capturePayment: LRCapturePayment(
    userId: 'user_123',
    paymentId: 'order_456',
    amount: 499.0,
    type: PaymentType.FIRST_PAYMENT,
    status: PaymentStatus.PAYMENT_COMPLETED,
  ),
);
```

After:

```dart
await LinkRunner().trackEvent(
  eventName: 'FIRST_PAYMENT',
  eventData: {
    'amount': 499.0,
    'paymentId': 'order_456',
    'currency': 'INR',
    'userId': 'user_123',
    'status': PaymentStatus.PAYMENT_COMPLETED,
  },
);
```

Rename `capturePayment` to `trackEvent`, pass the old `type` as `eventName` with the exact same spelling, and move the fields into `eventData`. `currency` is new and required. If you called `capturePayment` without a `type` (or with `PaymentType.DEFAULT_PAYMENT`), use `eventName: 'DEFAULT'`.

### Payment names and dashboard mappings

The event name you pass becomes the payment type in reports and in your dashboard event mappings, and it is stored exactly as you send it. If you used one of the old payment types, pass it in uppercase exactly as before (for example `FIRST_PAYMENT` or `DEFAULT`), so your existing mappings, reports and partner templates keep working with no change. A different spelling such as `first_payment` is a new payment type. If you pick a new name such as `purchase`, add a mapping for it in the dashboard before you release, or those payments are not sent to ad networks. `capturePayment` without a type was stored as `DEFAULT`.
## 4.4.2

- Bumped the bundled native iOS SDK to LinkrunnerKit 4.3.2. Fixes SKAdNetwork postbacks arriving with no conversion value on iOS 17.4 and above. LinkrunnerKit 4.1.0 to 4.3.1 called only `AdAttributionKit.Postback.updateConversionValue` on those versions, and Apple mirrors SKAdNetwork updates into AdAttributionKit but not the other way round, so installs from SKAdNetwork-signed networks such as Meta and Google got postbacks with no conversion value. 4.3.2 calls both `Postback.updateConversionValue` and `SKAdNetwork.updatePostbackConversionValue`. No Dart or API changes. Android is unchanged (android-sdk 4.4.0).

## 4.4.1

- Bumped the bundled native iOS SDK to LinkrunnerKit 4.3.1. Fixes an `EXC_BAD_ACCESS (KERN_INVALID_ADDRESS)` crash at app launch on iOS, in frames like `DeviceData`, `getAttributionToken`, `setUserData` and `makeRequestWithRetry`, that could happen when `init`, `setUserData`, `trackEvent` and other calls ran at the same time. LinkrunnerKit 4.1.0 to 4.3.0 shared the cached AdServices token between those calls without a lock, and every piece of shared state is now locked. No Dart or API changes. The iOS plugin now also marks the SDK as initialized on the main thread, where every method call reads it. Android is unchanged (android-sdk 4.4.0).

## 4.4.0

- Bumped the bundled native Android SDK to 4.4.0. Android device data now includes `device_model` (`Build.MODEL`, for example `SM-M315F`), so Device Model is filled for Android users on the dashboard and in ad network postbacks. `device_name` is unchanged. No Dart or API changes. iOS is unchanged (LinkrunnerKit 4.3.0).

## 4.3.2

- Bumped the bundled native Android SDK to 4.3.2. Fixes a launch crash (`NoSuchMethodException: androidx.work.impl.WorkDatabase_Impl.<init>`) in Android release builds shrunk by R8 on Android Gradle Plugin 9, for example Expo 58 release builds where shrinking is on by default. With only that crash patched, `init`, `signup`, `trackEvent`, `capturePayment` and the other queued calls were never sent. The native SDK's consumer ProGuard rules now keep the constructors WorkManager creates by reflection, so apps need no rule of their own. No Dart or API changes. iOS is unchanged (LinkrunnerKit 4.3.0).

## 4.3.1

- Bumped the bundled native Android SDK to 4.3.1. Keystore work and blocking disk writes no longer run on the calling thread, a normal app launch does no Keystore write, and the WebView user agent is cached so it is not rebuilt on every cold start. No Dart or API changes. iOS is unchanged (LinkrunnerKit 4.3.0).

## 4.3.0

- `setUserData` no longer needs a customer user id, so it can be called right after `init`. `LRUserData.id` is now optional (`String?`, no longer `required`): pass only the analytics ids you have (for example `mixpanelDistinctId`, `amplitudeDeviceId`, `posthogDistinctId`) and add `id` later, once your app knows the user. Linkrunner sets its attribution properties (`lr_campaign`, `lr_ad_network`) on the profiles of the analytics tools you identified, when that integration is configured for your project. Existing `LRUserData(id: ...)` calls compile unchanged; code that reads `userData.id` now gets a nullable value.
- `signup` still requires `id` and now throws an `ArgumentError` when it is missing or empty.
- A `setUserData` call without `id` no longer clears the stored customer user id on either platform (the bridges used to send `""`), so custom events keep their `user_id`.
- Added `LRUserData.moengageUserId`, so MoEngage profiles receive Linkrunner attribution.
- Requires the bundled native SDKs Android 4.3.0 and iOS LinkrunnerKit 4.3.0.

## 4.2.0

- `AttributionData` from `getAttributionData()` now has `gaid` and `idfa`, the advertising identifiers Linkrunner recorded the install with. Use them to join Linkrunner attribution with your own data instead of reading the identifier again on the device. Both are nullable: `gaid` is null on iOS and when no advertising ID is available on Android, and `idfa` is null on Android and when App Tracking Transparency is not authorized on iOS. Existing code compiles unchanged.
- Requires the bundled native SDKs Android 4.2.0 and iOS LinkrunnerKit 4.2.0, which add these fields.

## 4.1.2

- Fixed a fatal Android crash from `enablePIIHashing()`: `PlatformException(ENABLE_PII_HASHING_FAILED, Context not set)` reaching `PlatformDispatcher.onError`. The native Android SDK required an application context that is only set inside `init()`, so calling `enablePIIHashing()` before `init()` — or right after an un-awaited `init()` — threw, and the Dart wrapper rethrew into an app that had nothing awaiting the call. Fixed on both sides: the bundled Android SDK is now 4.1.1, where the call is safe before `init()` and the flag is persisted during initialization, and `LinkRunner.enablePIIHashing()` now logs failures instead of rethrowing, since it is a fire-and-forget configuration setter. A pre-`init()` call is also no longer silently discarded. iOS was never affected.
- `enablePIIHashing(true)` now hashes `name`, `email` and `phone` on Android. Before, the native Android SDK stored the flag but never applied it, so `signup` and `setUserData` sent those fields in plain text while iOS sent SHA-256 hashes. Android now sends the same lowercase SHA-256 hex as iOS, so the same input gives the same hash on both platforms. Nothing changes when hashing is off. The fix ships in the bundled native Android SDK 4.1.1, so there is no Dart change.

## 4.1.1

- Fixed a Swift compiler error that broke every iOS build on `4.0.1` through `4.1.0`: the iOS bridge passed an optional `paymentId` into `LinkrunnerKit.capturePayment`, which has required a non-optional `String` since LinkrunnerKit 4.0.0. Builds failed with `Value of optional type 'String?' must be unwrapped to a value of type 'String'` regardless of your Dart code. `paymentId` is now unwrapped at the method-channel boundary. No API change — `LRCapturePayment.paymentId` was already required and non-empty validated, so correct callers are unaffected. Android was never affected.

## 4.1.0

- Added support for Google Integrated Conversion Measurement (ICM) on iOS. The native SDK fetches Google's On-Device Measurement value during initialization and forwards it to Linkrunner. There is no Dart API to call, but ICM is **opt-in**: it stays inactive until you add Google's SDK to your app (see below). ICM is iOS-only for now; Android is unaffected.
- **To enable ICM on iOS**, add Google's On-Device Measurement SDK to your app's `ios/Podfile`:

  ```ruby
  pod 'GoogleAdsOnDeviceConversion'
  ```

  If your app already uses the Firebase iOS SDK (11.14.0+) you have it and need nothing further. LinkrunnerKit detects the SDK at runtime rather than depending on it, so apps that skip this carry none of its weight — no extra dependency, no size increase. CocoaPods adds the required `-ObjC` and `-lc++` linker flags for you, so Flutter apps have no Build Settings changes to make. To confirm it is live, initialize with `debug: true` and look for `odm_available=true` in the iOS logs; `odm_available=false` means Google's SDK is not linked.
- Bumped native iOS SDK to `LinkrunnerKit 4.1.0` (ICM plus the consent model) and native Android SDK to `io.linkrunner:android-sdk:4.1.0` (consent model only).
- Fixed the iOS podspec version, which had drifted to `3.4.0` while `pubspec.yaml` was on `4.0.1`. Both now track the package version.
- `setConsent(LRConsent(...))` for Google Ads consent: `isEEA`, `hasConsentForDataUsage` and `hasConsentForAdsPersonalization`, each `ConsentStatus.GRANTED` / `.DENIED` / `.UNKNOWN` (field names match the native iOS and Android SDKs; they are sent as `is_eea`, `ad_user_data` and `ad_personalization`). Call it before `init` and again whenever your CMP state changes. Omitted signals default to `.UNKNOWN` and are dropped from the payload rather than sent as a denial. Supported on iOS and Android.

## 4.0.3

- Bumped the native Android SDK to `io.linkrunner:android-sdk:4.0.2` to prevent signup from sending an empty install instance ID when it runs concurrently with initialization.

## 4.0.2

- Fixed `setAdditionalData` on Android by aligning the native bridge argument key with Flutter and iOS.

## 4.0.1

- Exposed ad-network attribution fields in attribution data: `adNetworkCampaignId`, `adSetId`, `adSetName`, `adCreativeId`, `adCreativeName`.
- Bumped native Android SDK to `io.linkrunner:android-sdk:4.0.1` and native iOS SDK to `LinkrunnerKit 4.0.1`.

## 4.0.0

- **Breaking:** `paymentId` is now required in `capturePayment`; the call throws before dispatch when it is missing
- Bumped native Android SDK to `io.linkrunner:android-sdk:4.0.0`
- Bumped native iOS SDK to `LinkrunnerKit 4.0.0`

## 3.10.0

- Added `setCustomerUserId(userId)` method to attach your own user identifier to the device after `init()` — once set, the id is stored on-device and automatically included in every `trackEvent` call, so you no longer need to pass it on each event. Throws if the id is empty.
- Bumped native Android SDK to `io.linkrunner:android-sdk:3.9.1` and native iOS SDK to `LinkrunnerKit 3.11.0` for native `user_id` auto-attach support

## 3.9.1

- Bumped native Android SDK to `io.linkrunner:android-sdk:3.8.1` — token, signature key id, and signature secret key are now encrypted at rest in SharedPreferences using AES-256-GCM with a hardware-backed AndroidKeyStore key (StrongBox when available); legacy plaintext keys from prior versions are wiped atomically on the first `init()` after upgrade

## 3.9.0

- Added `handleDeeplink()` method for re-engagement attribution tracking

## 3.8.0

- Added support for Netcore device GUID (netcoreDeviceGuid) field in user data collection

## 3.7.0

- Added eventData parameter to capture payment method to support meta commerce event manager

## 3.6.3

- Added support for Google Analytics Session ID (gaSessionId) field in user data collection

## 3.6.2

- Added support for Meta view through attribution

## 3.6.1

- Upgraded the native android version to fix obfuscation errors due to TypeToken class

## 3.6.0

- Upgraded the native iOS version to support apple search ads attribution

## 3.5.1

- Removed unused dependencies and modules

## 3.5.0

- Added support to pass disableAaid flag to Android SDK

## 3.4.0

- Added support to pass disableIdfa flag to iOS SDK

## 3.3.0

-   Added Braze device ID and Google Analytics app instance ID fields to user data collection

## 3.2.1

-   Added `setPushToken()` function for push notification tracking
-   Added Android backup configuration files for proper data handling
-   Enhanced SDK initialization with platform and version parameters
-   Updated native SDK dependencies (iOS LinkrunnerKit to 3.2.0)
-   Removed deprecated `getVersion()` method
-   Improved cross-platform consistency and code cleanup

## 3.0.1

-   Flutter package for Linkrunner.io
