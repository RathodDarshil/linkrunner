import 'dart:developer' as developer;
import 'package:flutter/services.dart';
import 'models/attribution_data.dart';
import 'models/lr_capture_payment.dart';
import 'models/lr_consent.dart';
import 'models/lr_remove_payment.dart';
import 'models/lr_user_data.dart';
import 'models/deeplink_data.dart';
import 'constants.dart';

/// Native bridge for LinkRunner SDK
/// Handles communication between Flutter and native iOS/Android SDKs
class LinkRunnerNativeBridge {
  static const MethodChannel _channel = MethodChannel('linkrunner_native');
  
  /// Initialize the native SDK with project token
  /// Optionally pass the client SDK platform and version so native Android can be configured before init
  static Future<void> init(
    String token,
    String? secretKey,
    String? keyId,
    bool? disableIdfa,
    bool debug, [
    String platform = 'FLUTTER',
    String? packageVersion,
    bool? privacyMode,
  ]) async {
    try {
      final Map<String, dynamic> arguments = {
        'token': token,
        'debug': debug,
      };
      
      // Only include secretKey and keyId if they are provided
      if (secretKey != null) {
        arguments['secretKey'] = secretKey;
      }
      if (keyId != null) {
        arguments['keyId'] = keyId;
      }
      // iOS uses disableIdfa
      if (disableIdfa != null) {
        arguments['disableIdfa'] = disableIdfa;
      }
      // Omit privacyMode when null so native keeps its stored value.
      // Sending false would turn a stored true off.
      if (privacyMode != null) {
        arguments['privacyMode'] = privacyMode;
      }
      // Provide SDK platform and version so Android can call configureSDK before init
      arguments['platform'] = platform;
      if (packageVersion != null) {
        arguments['packageVersion'] = packageVersion;
      }
      
      var res = await _channel.invokeMethod('init', arguments);
      developer.log(res.toString(), name: packageName);
      developer.log('Linkrunner initialized successfully 🔥', name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to initialize native SDK: ${e.message}', 
          error: e, name: packageName);
      rethrow;
    }
  }
  
  /// Get attribution data from native SDK
  static Future<AttributionData?> getAttributionData() async {
    try {
      final result = await _channel.invokeMethod('getAttributionData');
      
      if (result == null) {
        developer.log('Attribution data result is null', name: packageName);
        return null;
      }
      
      // Handle empty map case (when attribution data is not available)
      if (result is Map && result.isEmpty) {
        developer.log('Attribution data result is empty', name: packageName);
        return null;
      }
      
      // Recursively convert the result to Map<String, dynamic>
      final Map<String, dynamic> attributionMap = _convertToStringDynamicMap(result);
      
      return AttributionData.fromJSON(attributionMap);
    } on PlatformException catch (e) {
      developer.log('Failed to get attribution data: ${e.message}', 
          error: e, name: packageName);
      rethrow;
    } catch (e) {
      developer.log('Failed to parse attribution data: ${e.toString()}', 
          error: e, name: packageName);
      rethrow;
    }
  }
  
  /// Recursively convert Map<Object?, Object?> to Map<String, dynamic>
  static Map<String, dynamic> _convertToStringDynamicMap(dynamic input) {
    if (input is Map) {
      final Map<String, dynamic> result = {};
      input.forEach((key, value) {
        if (key != null) {
          final String stringKey = key.toString();
          if (value is Map) {
            result[stringKey] = _convertToStringDynamicMap(value);
          } else if (value is List) {
            result[stringKey] = _convertList(value);
          } else {
            result[stringKey] = value;
          }
        }
      });
      return result;
    }
    throw ArgumentError('Input must be a Map, got: ${input.runtimeType}');
  }
  
  /// Convert List elements recursively
  static List<dynamic> _convertList(List<dynamic> input) {
    return input.map((item) {
      if (item is Map) {
        return _convertToStringDynamicMap(item);
      } else if (item is List) {
        return _convertList(item);
      } else {
        return item;
      }
    }).toList();
  }
  
  /// Trigger user signup event
  static Future<void> signup({
    required LRUserData userData,
    Map<String, dynamic>? data,
  }) async {
    try {
      final Map<String, dynamic> arguments = {
        'userData': userData.toJSON(),
        'data': data ?? {},
      };
      
      await _channel.invokeMethod('signup', arguments);
      developer.log('Signup event triggered successfully', name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to trigger signup: ${e.message}', 
          error: e, name: packageName);
      rethrow;
    }
  }
  
  /// Set user data
  static Future<void> setUserData({required LRUserData userData}) async {
    try {
      await _channel.invokeMethod('setUserData', {
        'userData': userData.toJSON(),
      });
      developer.log('User data set successfully', name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to set user data: ${e.message}', 
          error: e, name: packageName);
      rethrow;
    }
  }
  
  /// Set additional integration data
  static Future<void> setAdditionalData({
    required Map<String, dynamic> integrationData,
  }) async {
    try {
      await _channel.invokeMethod('setAdditionalData', {
        'integrationData': integrationData,
      });
      developer.log('Additional data set successfully', name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to set additional data: ${e.message}', 
          error: e, name: packageName);
      rethrow;
    }
  }
  
  // PaymentStatus values cross the channel as their names.
  static Map<String, dynamic> _bridgeEventData(Map<String, dynamic>? eventData) {
    if (eventData == null) return {};
    final status = eventData['status'];
    if (status is! PaymentStatus) return eventData;
    return {...eventData, 'status': status.name};
  }

  /// Track custom event
  static Future<void> trackEvent({
    required String eventName,
    Map<String, dynamic>? eventData,
    String? eventId,
  }) async {

    try {
      final Map<String, dynamic> arguments = {
        'eventName': eventName,
        'eventData': _bridgeEventData(eventData),
      };
      // Only include eventId if it is provided
      if (eventId != null) {
        arguments['eventId'] = eventId;
      }
      
      await _channel.invokeMethod('trackEvent', arguments);
      developer.log('Event tracked successfully: $eventName', name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to track event: ${e.message}', 
          error: e, name: packageName);
      rethrow;
    }
  }
  
  @Deprecated('Use trackEvent with amount, paymentId and currency in eventData')
  static Future<void> capturePayment({
    // ignore: deprecated_member_use_from_same_package
    required LRCapturePayment capturePayment,
  }) async {
    try {
      final Map<String, dynamic> arguments = {
        'userId': capturePayment.userId,
        'amount': capturePayment.amount,
        'paymentId': capturePayment.paymentId,
        // ignore: deprecated_member_use_from_same_package
        'type': capturePayment.type?.name ?? PaymentType.DEFAULT_PAYMENT.name,
        'status': capturePayment.status?.name ?? PaymentStatus.PAYMENT_COMPLETED.name,
        'eventData': capturePayment.eventData,
      };
      
      await _channel.invokeMethod('capturePayment', arguments);
      developer.log('Payment captured successfully', name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to capture payment: ${e.message}', 
          error: e, name: packageName);
      rethrow;
    }
  }
  
  @Deprecated('Send the same paymentId with status PAYMENT_CANCELLED through trackEvent')
  static Future<void> removePayment({
    // ignore: deprecated_member_use_from_same_package
    required LRRemovePayment removePayment,
  }) async {
    try {
      final Map<String, dynamic> arguments = {
        'userId': removePayment.userId,
        'paymentId': removePayment.paymentId,
      };
      
      await _channel.invokeMethod('removePayment', arguments);
      developer.log('Payment removed successfully', name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to remove payment: ${e.message}', 
          error: e, name: packageName);
      rethrow;
    }
  }
  
  /// Check if native SDK is available
  static Future<bool> isNativeSDKAvailable() async {
    try {
      final bool result = await _channel.invokeMethod('isAvailable');
      return result;
    } on PlatformException catch (e) {
      developer.log('Native SDK not available: ${e.message}', 
          error: e, name: packageName);
      return false;
    }
  }

  /// Enable or disable PII (Personally Identifiable Information) hashing
  static Future<void> enablePIIHashing({required bool enabled}) async {
    try {
      await _channel.invokeMethod('enablePIIHashing', {
        'enabled': enabled,
      });
      developer.log('PII hashing ${enabled ? 'enabled' : 'disabled'} successfully', 
          name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to ${enabled ? 'enable' : 'disable'} PII hashing: ${e.message}', 
          error: e, name: packageName);
      rethrow;
    }
  }

  /// Set push notification token for the current user
  static Future<void> setPushToken({required String pushToken}) async {
    try {
      await _channel.invokeMethod('setPushToken', {
        'pushToken': pushToken,
      });
      developer.log('Push token set successfully', name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to set push token: ${e.message}',
          error: e, name: packageName);
      rethrow;
    }
  }

  static Future<void> setCustomerUserId({required String userId}) async {
    try {
      await _channel.invokeMethod('setCustomerUserId', {
        'userId': userId,
      });
      developer.log('Customer user id set successfully', name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to set customer user id: ${e.message}',
          error: e, name: packageName);
      rethrow;
    }
  }

  /// Disable AAID (Google Advertising ID) collection on Android
  /// This is useful for apps targeting children or families to comply with Google Play's Family Policy
  /// Note: This only affects Android. iOS uses disableIdfa parameter in init()
  static Future<void> setDisableAaidCollection({required bool disabled}) async {
    try {
      await _channel.invokeMethod('setDisableAaidCollection', {
        'disabled': disabled,
      });
      developer.log('AAID collection ${disabled ? 'disabled' : 'enabled'} successfully', 
          name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to ${disabled ? 'disable' : 'enable'} AAID collection: ${e.message}', 
          error: e, name: packageName);
      rethrow;
    }
  }

  /// Attribute this install to an OEM or carrier preload partner. Android only; no-op on iOS.
  static Future<void> setPreinstallAttribution({
    required String partner,
    String? campaign,
    String? siteId,
  }) async {
    try {
      await _channel.invokeMethod('setPreinstallAttribution', {
        'partner': partner,
        if (campaign != null) 'campaign': campaign,
        if (siteId != null) 'siteId': siteId,
      });
      developer.log('Preinstall attribution set successfully', name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to set preinstall attribution: ${e.message}',
          error: e, name: packageName);
      rethrow;
    }
  }

  /// Set the Google Ads consent state, normally from your Consent Management Platform.
  /// Supported on iOS and Android.
  static Future<void> setConsent(LRConsent consent) async {
    try {
      await _channel.invokeMethod('setConsent', consent.toJSON());
      developer.log('Consent set successfully', name: packageName);
    } on PlatformException catch (e) {
      developer.log('Failed to set consent: ${e.message}',
          error: e, name: packageName);
      rethrow;
    }
  }

  /// Check if AAID collection is currently disabled (Android only)
  /// Returns true if AAID collection is disabled, false otherwise
  static Future<bool> isAaidCollectionDisabled() async {
    try {
      final bool result = await _channel.invokeMethod('isAaidCollectionDisabled');
      return result;
    } on PlatformException catch (e) {
      developer.log('Failed to check AAID collection status: ${e.message}', 
          error: e, name: packageName);
      return false;
    }
  }

  /// Handle a deeplink for re-engagement attribution
  /// Call this method when the app is opened via a deeplink, regardless of app state
  static Future<DeeplinkData?> handleDeeplink({required String deeplinkUrl}) async {
    try {
      final result = await _channel.invokeMethod('handleDeeplink', {
        'deeplinkUrl': deeplinkUrl,
      });

      if (result == null || (result is Map && result.isEmpty)) {
        return null;
      }

      final Map<String, dynamic> resultMap = _convertToStringDynamicMap(result);
      return DeeplinkData.fromJSON(resultMap);
    } on PlatformException catch (e) {
      developer.log('Failed to handle deeplink: ${e.message}', 
          error: e, name: packageName);
      rethrow;
    }
  }
}