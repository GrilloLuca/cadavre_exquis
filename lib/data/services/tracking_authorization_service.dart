import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The user's App Tracking Transparency answer.
enum TrackingAuthorization { authorized, denied, restricted, notDetermined }

/// App Tracking Transparency on iOS, through the `cadavre_exquisite/tracking`
/// channel registered in `ios/Runner/AppDelegate.swift`.
///
/// The App Store requires the ATT prompt before any data used to track is
/// collected (guideline 5.1.2(i)): the ads repository calls [request] before
/// it starts the ads SDK. On other platforms it answers
/// [TrackingAuthorization.notDetermined] without doing anything.
class TrackingAuthorizationService {
  TrackingAuthorizationService({
    MethodChannel? channel,
    TargetPlatform? platform,
  })  : _channel = channel ?? const MethodChannel('cadavre_exquisite/tracking'),
        _platform = platform ?? defaultTargetPlatform;

  final MethodChannel _channel;
  final TargetPlatform _platform;

  /// Shows the system prompt if the user hasn't answered it yet (iOS shows it
  /// at most once), and returns the answer. Never throws: on any failure it
  /// returns [TrackingAuthorization.notDetermined], which the ads SDK treats
  /// as no permission.
  Future<TrackingAuthorization> request() async {
    if (kIsWeb || _platform != TargetPlatform.iOS) {
      return TrackingAuthorization.notDetermined;
    }
    try {
      final status =
          await _channel.invokeMethod<String>('requestAuthorization');
      return TrackingAuthorization.values.firstWhere(
        (value) => value.name == status,
        orElse: () => TrackingAuthorization.notDetermined,
      );
    } catch (e) {
      debugPrint('TrackingAuthorizationService: request failed: $e');
      return TrackingAuthorization.notDetermined;
    }
  }
}
