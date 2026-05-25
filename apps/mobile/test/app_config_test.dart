import 'package:cursimob/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig dev defaults', () {
    test('uses localhost http in debug', () {
      expect(AppConfig.apiBaseUrl, startsWith('http://'));
      expect(AppConfig.wsBaseUrl, startsWith('ws://'));
    });
  });
}
