import 'dart:async';
import 'dart:convert';

import 'package:clever/core/config/api_config.dart';
import 'package:clever/core/services/device_id_service.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const channel = MethodChannel('com.clevermaster.app/device_id');

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    DeviceIdService.resetForTesting();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    DeviceIdService.resetForTesting();
  });

  test('hashes valid persistent ID with v2 namespace into 64-char hex', () async {
    const rawId = 'a1b2c3d4e5f60708';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'getPersistentId');
          return rawId;
        });

    final identity = await DeviceIdService.getDeviceIdentity();
    final expectedHash = sha256.convert(utf8.encode('v2:$rawId')).toString();

    expect(identity, isNotNull);
    expect(identity!.version, 2);
    expect(identity.id, expectedHash);
    expect(identity.id, hasLength(64));
    expect(await DeviceIdService.getDeviceId(), expectedHash);
  });

  test('rejects null, empty, short, legacy emulator, and all-zero IDs', () async {
    for (final invalid in <String?>[
      null,
      '',
      '   ',
      'short1',
      '9774d56d682e549c',
      '9774D56D682E549C',
      '0000000000000000',
    ]) {
      DeviceIdService.resetForTesting();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async => invalid);

      expect(
        await DeviceIdService.getDeviceIdentity(),
        isNull,
        reason: 'Expected "$invalid" to be rejected',
      );
      expect(await DeviceIdService.getDeviceId(), isNull);
    }
  });

  test('deduplicates concurrent getDeviceIdentity calls into one channel call', () async {
    var calls = 0;
    final completer = Completer<String>();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) {
          calls++;
          return completer.future;
        });

    final f1 = DeviceIdService.getDeviceIdentity();
    final f2 = DeviceIdService.getDeviceIdentity();
    completer.complete('deadbeef12345678');

    final results = await Future.wait([f1, f2]);
    expect(calls, 1);
    expect(results[0]?.id, results[1]?.id);
    expect(results[0]?.version, 2);
  });

  test('clears in-flight future after error so subsequent retry succeeds', () async {
    var calls = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
          calls++;
          if (calls == 1) {
            throw PlatformException(code: 'TEMP_FAIL');
          }
          return 'retry1234567890';
        });

    final first = await DeviceIdService.getDeviceIdentity();
    final second = await DeviceIdService.getDeviceIdentity();

    expect(first, isNull);
    expect(second, isNotNull);
    expect(second!.version, 2);
    expect(calls, 2);
  });

  test('ApiConfig sends X-Device-Id-Version=2 for native identity and omits it for injected provider', () async {
    const rawId = '1234567890abcdef';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => rawId);

    final nativeHeaders = await ApiConfig.getAuthHeaders(
      tokenProvider: () async => 'jwt',
    );
    expect(
      nativeHeaders['X-Device-Id'],
      sha256.convert(utf8.encode('v2:$rawId')).toString(),
    );
    expect(nativeHeaders['X-Device-Id-Version'], '2');

    final injectedHeaders = await ApiConfig.getAuthHeaders(
      tokenProvider: () async => 'jwt',
      deviceIdProvider: () async => 'custom-test-id',
    );
    expect(injectedHeaders['X-Device-Id'], 'custom-test-id');
    expect(injectedHeaders.containsKey('X-Device-Id-Version'), isFalse);
  });
}
