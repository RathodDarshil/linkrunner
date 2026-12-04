import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkrunner/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('linkrunner_native');
  final calls = <MethodCall>[];
  Object? Function(MethodCall call)? respond;

  setUp(() {
    calls.clear();
    respond = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return respond?.call(call);
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Map<dynamic, dynamic> preinstallArgs() {
    final matching =
        calls.where((c) => c.method == 'setPreinstallAttribution').toList();
    expect(matching, hasLength(1));
    return matching.single.arguments as Map<dynamic, dynamic>;
  }

  group('setPreinstallAttribution', () {
    test('forwards partner, campaign and siteId', () async {
      await LinkRunner().setPreinstallAttribution(
        partner: 'acme_oem',
        campaign: 'oem_q4',
        siteId: 'site_7',
      );

      expect(preinstallArgs(), {
        'partner': 'acme_oem',
        'campaign': 'oem_q4',
        'siteId': 'site_7',
      });
    });

    test('omits campaign and siteId when not passed', () async {
      await LinkRunner().setPreinstallAttribution(partner: 'acme_oem');

      expect(preinstallArgs(), {'partner': 'acme_oem'});
    });

    test('blank partner is not sent to the platform', () async {
      await LinkRunner().setPreinstallAttribution(partner: '');
      await LinkRunner().setPreinstallAttribution(partner: '   ', campaign: 'oem_q4');

      expect(calls.where((c) => c.method == 'setPreinstallAttribution'), isEmpty);
    });

    test('does not throw when the platform call fails', () async {
      respond = (_) =>
          throw PlatformException(code: 'SET_PREINSTALL_ATTRIBUTION_FAILED');

      await expectLater(
        LinkRunner().setPreinstallAttribution(partner: 'acme_oem'),
        completes,
      );
      expect(calls.single.method, 'setPreinstallAttribution');
    });

    test('does not throw when the platform has no handler', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);

      await expectLater(
        LinkRunner().setPreinstallAttribution(partner: 'acme_oem'),
        completes,
      );
    });
  });
}
