import 'dart:developer' as developer;

import 'package:linkrunner/models/attribution_data.dart';
import 'package:linkrunner/models/lr_capture_payment.dart';
import 'package:linkrunner/models/lr_consent.dart';
import 'package:linkrunner/models/lr_remove_payment.dart';
import 'package:linkrunner/models/deeplink_data.dart';

import 'constants.dart';
import 'linkrunner_native_bridge.dart';
import 'models/lr_user_data.dart';

class LinkRunner {
  static final LinkRunner _singleton = LinkRunner._internal();

  final String packageVersion = '5.4.0';

  String? token;

  LinkRunner._internal();

  factory LinkRunner() => _singleton;

  Future<AttributionData?> getAttributionData() async {
    try {
      return await LinkRunnerNativeBridge.getAttributionData();
    } catch (e) {
      developer.log(
        'Error getting attribution data',
        error: e,
        name: packageName,
      );
      rethrow;
    }
  }

  /// Initialize the LinkRunner SDK
  /// 
  /// [token] - Your LinkRunner project token (required)
  /// [secretKey] - Optional secret key for SDK signature
  /// [keyId] - Optional key ID for SDK signature
  /// [disableIdfa] - Disable IDFA collection on iOS (default: false)
  /// [debug] - Enable debug mode (default: false)
  /// [privacyMode] - Stop collecting every device-level identifier (advertising IDs,
  /// IDFV, Android ID, App Set ID, local IP, carrier). Use it for apps directed at
  /// children. `true` stays on across launches until you pass `false`. Leave it
  /// null to keep the stored value (default: off).
  /// 
  /// Note: To disable AAID collection on Android, use setDisableAaidCollection() method
  Future<void> init(String token,
      [String? secretKey,
      String? keyId,
      bool disableIdfa = false,
      bool debug = false,
      bool? privacyMode]) async {
    if (token.isEmpty) {
      developer.log(
        'Linkrunner needs your project token to initialize!',
        name: packageName,
      );
      throw Exception('Linkrunner needs your project token to initialize!');
    }

    this.token = token;

    try {
      await LinkRunnerNativeBridge.init(
        token,
        secretKey,
        keyId,
        disableIdfa,
        debug,
        'FLUTTER',
        packageVersion,
        privacyMode,
      );
    } catch (e) {
      developer.log('Failed to initialize SDK: $e');
    }
  }

  Future<void> signup({
    required LRUserData userData,
    Map<String, dynamic>? data,
  }) async {
    try {
      await LinkRunnerNativeBridge.signup(userData: userData, data: data);

      developer.log('Linkrunner: Signup called 🔥');

      return;
    } catch (e) {
      developer.log(
        'Linkrunner: Signup failed',
        name: packageName,
        error: e,
      );

      rethrow;
    }
  }

  Future<void> setUserData({
    required LRUserData userData,
  }) async {
    try {
      await LinkRunnerNativeBridge.setUserData(userData: userData);

      developer.log('Linkrunner: User data set successfully');

      return;
    } catch (e) {
      developer.log(
        'Linkrunner: User data set failed',
        name: packageName,
        error: e,
      );
      return;
    }
  }

  Future<void> setAdditionalData({
    required Map<String, dynamic> integrationData,
  }) async {
    try {
      await LinkRunnerNativeBridge.setAdditionalData(
        integrationData: integrationData,
      );

      developer.log('Linkrunner: Additional data set successfully');

      return;
    } catch (e) {
      developer.log(
        'Linkrunner: Additional data set failed',
        name: packageName,
        error: e,
      );
      rethrow;
    }
  }

  @Deprecated('Use trackEvent with amount, paymentId and currency in eventData')
  Future<void> capturePayment({
    // ignore: deprecated_member_use_from_same_package
    required LRCapturePayment capturePayment,
  }) async {
    try {
      // ignore: deprecated_member_use_from_same_package
      await LinkRunnerNativeBridge.capturePayment(
          capturePayment: capturePayment);

      developer.log('Linkrunner: Payment captured successfully 💸');

      return;
    } catch (e) {
      developer.log(
        'Linkrunner: Payment captured failed',
        name: packageName,
        error: e,
      );
      return;
    }
  }

  @Deprecated('Send the same paymentId with status PAYMENT_CANCELLED through trackEvent')
  Future<void> removePayment({
    // ignore: deprecated_member_use_from_same_package
    required LRRemovePayment removePayment,
  }) async {
    try {
      // ignore: deprecated_member_use_from_same_package
      await LinkRunnerNativeBridge.removePayment(removePayment: removePayment);

      return;
    } catch (e) {
      developer.log(
        'Linkrunner: Payment removed failed',
        name: packageName,
        error: e,
      );
      return;
    }
  }

  //  [eventId] - Optional event identifier. Accepts [String] or [num] (int/double).
  //  Numbers will be automatically converted to strings.
  //  [eventData] - A payment when it holds amount, paymentId and currency (plus userId and optional status).
  Future<void> trackEvent({
    required String eventName,
    Map<String, dynamic>? eventData,
    Object? eventId,
  }) async {
    try {
      String? convertedEventId;
      if (eventId != null) {
        if (eventId is num) {
          convertedEventId = eventId.toString();
        } else if (eventId is String) {
          convertedEventId = eventId;
        } else {
          convertedEventId = null;
        }
      }
      
      await LinkRunnerNativeBridge.trackEvent(
          eventName: eventName,
          eventData: eventData,
          eventId: convertedEventId);

      developer.log('Linkrunner: Event tracked successfully > $eventName');

      return;
    } catch (e) {
      developer.log(
        'Linkrunner: Event tracked failed',
        name: packageName,
        error: e,
      );

      rethrow;
    }
  }

  /// Enable or disable PII (Personally Identifiable Information) hashing
  /// When enabled, sensitive user data like name, email, and phone will be hashed using SHA-256
  /// before being sent to the server
  ///
  /// - Parameter enabled: Whether PII hashing should be enabled (defaults to true)
  ///
  /// This is a fire-and-forget configuration setter and never throws. Most callers do
  /// not await it, so a rethrown platform error would escape to
  /// `PlatformDispatcher.onError` and crash the host app; failures are logged instead.
  Future<void> enablePIIHashing([bool enabled = true]) async {
    try {
      await LinkRunnerNativeBridge.enablePIIHashing(enabled: enabled);
      developer.log(
        'Linkrunner: PII hashing ${enabled ? 'enabled' : 'disabled'} successfully',
        name: packageName,
      );
    } catch (e) {
      developer.log(
        'Linkrunner: Failed to ${enabled ? 'enable' : 'disable'} PII hashing',
        name: packageName,
        error: e,
      );
    }
  }

  /// Set the push notification token for the current device
  /// This enables LinkRunner to send push notifications to this device
  ///
  /// - Parameter pushToken: The push notification token from FCM (Android)
  /// - Throws: Exception if the push token is empty or if setting the token fails
  Future<void> setPushToken(String pushToken) async {
    if (pushToken.isEmpty) {
      developer.log(
        'Linkrunner: Push token cannot be empty',
        name: packageName,
      );
      throw Exception('Push token cannot be empty');
    }

    try {
      await LinkRunnerNativeBridge.setPushToken(pushToken: pushToken);
      developer.log(
        'Linkrunner: Push token set successfully',
        name: packageName,
      );
    } catch (e) {
      developer.log(
        'Linkrunner: Failed to set push token',
        name: packageName,
        error: e,
      );
      rethrow;
    }
  }

  Future<void> setCustomerUserId(String userId) async {
    if (userId.trim().isEmpty) {
      developer.log(
        'Linkrunner: Customer user id cannot be empty',
        name: packageName,
      );
      throw Exception('Customer user id cannot be empty');
    }

    try {
      await LinkRunnerNativeBridge.setCustomerUserId(userId: userId);
      developer.log(
        'Linkrunner: Customer user id set successfully',
        name: packageName,
      );
    } catch (e) {
      developer.log(
        'Linkrunner: Failed to set customer user id',
        name: packageName,
        error: e,
      );
      rethrow;
    }
  }

  /// Set the Google Ads consent state.
  ///
  /// Call it before [init] so the first payload carries the correct state, and call it
  /// again whenever your CMP state changes. Anything omitted or left
  /// [ConsentStatus.UNKNOWN] is reported as unknown rather than assumed granted, and is
  /// dropped from the payload entirely.
  ///
  /// Required only if you run Google App Campaigns and have users in the EEA, the UK,
  /// or Switzerland. Supported on iOS and Android.
  Future<void> setConsent(LRConsent consent) async {
    try {
      await LinkRunnerNativeBridge.setConsent(consent);
    } catch (e) {
      developer.log(
        'Linkrunner: Failed to set consent',
        name: packageName,
        error: e,
      );
    }
  }

  /// Disable AAID (Google Advertising ID) collection on Android
  /// When disabled, the SDK will not collect or send the Google Advertising ID (GAID).
  /// This is useful for apps targeting children or families to comply with Google Play's Family Policy.
  /// 
  /// Note: This only affects Android. For iOS, use the disableIdfa parameter in init()
  /// 
  /// - Parameter disabled: Whether AAID collection should be disabled (default: true)
  Future<void> setDisableAaidCollection([bool disabled = true]) async {
    try {
      await LinkRunnerNativeBridge.setDisableAaidCollection(disabled: disabled);
      developer.log(
        'Linkrunner: AAID collection ${disabled ? 'disabled' : 'enabled'} successfully',
        name: packageName,
      );
    } catch (e) {
      developer.log(
        'Linkrunner: Failed to ${disabled ? 'disable' : 'enable'} AAID collection',
        name: packageName,
        error: e,
      );
    }
  }

  /// Attribute this install to an OEM or carrier preload partner. Call before init().
  ///
  /// Android only; a blank partner is ignored. On iOS this is a no-op.
  ///
  /// - Parameter partner: The preload partner, for example the phone maker or carrier (required)
  /// - Parameter campaign: The preload campaign name
  /// - Parameter siteId: The partner's site or placement id
  Future<void> setPreinstallAttribution({
    required String partner,
    String? campaign,
    String? siteId,
  }) async {
    if (partner.trim().isEmpty) {
      developer.log(
        'Linkrunner: setPreinstallAttribution ignored, partner is required',
        name: packageName,
      );
      return;
    }
    try {
      await LinkRunnerNativeBridge.setPreinstallAttribution(
        partner: partner,
        campaign: campaign,
        siteId: siteId,
      );
    } catch (e) {
      developer.log(
        'Linkrunner: Failed to set preinstall attribution',
        name: packageName,
        error: e,
      );
    }
  }

  /// Check if AAID (Google Advertising ID) collection is currently disabled on Android
  /// Returns true if AAID collection is disabled, false otherwise
  /// 
  /// Note: This only affects Android. Always returns false on iOS.
  Future<bool> isAaidCollectionDisabled() async {
    try {
      return await LinkRunnerNativeBridge.isAaidCollectionDisabled();
    } catch (e) {
      developer.log(
        'Linkrunner: Failed to check AAID collection status',
        name: packageName,
        error: e,
      );
      return false;
    }
  }

  /// Handle a deeplink for re-engagement attribution.
  /// Call this method when the app is opened via a deeplink.
  ///
  /// - Parameter deeplinkUrl: The full deeplink URL that opened the app
  /// - Returns: [DeeplinkData] with attribution info, or null for invalid input
  Future<DeeplinkData?> handleDeeplink(String? deeplinkUrl) async {
    // Handle null, empty, or whitespace-only URLs gracefully
    if (deeplinkUrl == null || deeplinkUrl.trim().isEmpty) {
      return null;
    }

    try {
      return await LinkRunnerNativeBridge.handleDeeplink(deeplinkUrl: deeplinkUrl);
    } catch (e) {
      developer.log(
        'Linkrunner: handleDeeplink failed',
        name: packageName,
        error: e,
      );
      rethrow;
    }
  }
}
