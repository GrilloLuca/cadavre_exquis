import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cadavre_exquisite/data/services/tracking_authorization_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('cadavre_exquisite/tracking');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> calls;

  void answer(Object? Function() reply) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return reply();
    });
  }

  setUp(() => calls = []);
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('on iOS it asks the platform and maps the answer', () async {
    final service = TrackingAuthorizationService(platform: TargetPlatform.iOS);
    for (final status in TrackingAuthorization.values) {
      answer(() => status.name);
      expect(await service.request(), status);
    }
    expect(calls, everyElement('requestAuthorization'));
  });

  test('elsewhere it never calls the platform', () async {
    answer(() => 'authorized');
    final service =
        TrackingAuthorizationService(platform: TargetPlatform.android);
    expect(await service.request(), TrackingAuthorization.notDetermined);
    expect(calls, isEmpty);
  });

  test('a failure or an unknown answer means not determined', () async {
    final service = TrackingAuthorizationService(platform: TargetPlatform.iOS);
    answer(() => throw PlatformException(code: 'boom'));
    expect(await service.request(), TrackingAuthorization.notDetermined);
    answer(() => 'something new');
    expect(await service.request(), TrackingAuthorization.notDetermined);
  });
}
