import 'package:flutter_test/flutter_test.dart';
import 'package:simple_stock/core/utils/whatsapp_launcher.dart';

void main() {
  group('WhatsAppLauncher phone number formatting', () {
    test('formats local Bahrain number with leading zero (e.g. 036000000)', () {
      final formatted = WhatsAppLauncher.formatPhoneNumber('036000000', defaultCountryCode: '973');
      expect(formatted, equals('97336000000'));
    });

    test('formats local 8-digit Bahrain number (e.g. 36000000)', () {
      final formatted = WhatsAppLauncher.formatPhoneNumber('36000000', defaultCountryCode: '973');
      expect(formatted, equals('97336000000'));
    });

    test('formats Bahrain number with + and spaces (e.g. +973 3600 0000)', () {
      final formatted = WhatsAppLauncher.formatPhoneNumber('+973 3600 0000');
      expect(formatted, equals('97336000000'));
    });

    test('formats international number with + and dashes (e.g. +1-555-123-4567)', () {
      final formatted = WhatsAppLauncher.formatPhoneNumber('+1-555-123-4567');
      expect(formatted, equals('15551234567'));
    });

    test('formats international number with 00 prefix (e.g. 0097336000000)', () {
      final formatted = WhatsAppLauncher.formatPhoneNumber('0097336000000');
      expect(formatted, equals('97336000000'));
    });

    test('returns full international digits if already formatted without + (e.g. 97336000000)', () {
      final formatted = WhatsAppLauncher.formatPhoneNumber('97336000000');
      expect(formatted, equals('97336000000'));
    });
  });
}
