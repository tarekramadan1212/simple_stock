import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../features/invoicing/domain/entities/invoice.dart';

class WhatsAppLauncher {

  /// Formats raw phone number to international format required by WhatsApp.
  /// WhatsApp requires numbers to be digits only, with country code,
  /// without leading zeros, plus signs, brackets, or dashes.
  static String formatPhoneNumber(String rawPhone, {String defaultCountryCode = '973'}) {
    final cleanDefaultCode = defaultCountryCode.replaceAll(RegExp(r'\D'), '');
    String cleaned = rawPhone.trim();

    if (cleaned.isEmpty) return '';

    // If starts with '+', remove '+' and non-digits (e.g. "+973 3600 0000" -> "97336000000")
    if (cleaned.startsWith('+')) {
      return cleaned.replaceAll(RegExp(r'\D'), '');
    }

    // Remove non-digit characters
    cleaned = cleaned.replaceAll(RegExp(r'\D'), '');

    // If starts with '00' (international exit code, e.g. "00973...")
    if (cleaned.startsWith('00')) {
      return cleaned.substring(2);
    }

    // If starts with '0' (local number with trunk code, e.g. "036000000" -> "97336000000")
    if (cleaned.startsWith('0')) {
      return '$cleanDefaultCode${cleaned.substring(1)}';
    }

    // If local 8-digit number (standard length for Bahrain numbers without code)
    if (cleaned.length == 8 && !cleaned.startsWith(cleanDefaultCode)) {
      return '$cleanDefaultCode$cleaned';
    }

    // Otherwise return cleaned digits (already includes country code)
    return cleaned;
  }

  static Future<bool> shareInvoiceViaWhatsApp({
    required Invoice invoice,
    String? shopName,
    String defaultCountryCode = '973',
  }) async {
    final sanitizedPhone = formatPhoneNumber(
      invoice.customerPhone,
      defaultCountryCode: defaultCountryCode,
    );

    if (sanitizedPhone.isEmpty) {
      throw Exception('Invalid customer phone number');
    }

    final currencyFormatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final header = shopName != null && shopName.isNotEmpty
        ? '🧾 *Invoice from $shopName*'
        : '🧾 *Invoice ${invoice.invoiceNumber}*';

    final itemsSummary = invoice.items
        .map((item) => '• ${item.itemName} x${item.quantity} - ${currencyFormatter.format(item.itemTotal)}')
        .join('\n');

    final message = '''
$header
Invoice #: ${invoice.invoiceNumber}
Customer: ${invoice.customerName ?? 'Valued Customer'}
Date: ${DateFormat('yyyy-MM-dd').format(invoice.createdAt)}

*Items:*
$itemsSummary

*Subtotal:* ${currencyFormatter.format(invoice.subtotal)}
*Tax:* ${currencyFormatter.format(invoice.totalTax)}
*Grand Total:* ${currencyFormatter.format(invoice.totalAmount)}

Thank you for shopping with us!
''';

    final encodedMessage = Uri.encodeComponent(message.trim());
    final whatsappUri = Uri.parse('whatsapp://send?phone=$sanitizedPhone&text=$encodedMessage');
    final waMeUri = Uri.parse('https://wa.me/$sanitizedPhone?text=$encodedMessage');

    if (await canLaunchUrl(whatsappUri)) {
      return await launchUrl(whatsappUri);
    } else if (await canLaunchUrl(waMeUri)) {
      return await launchUrl(waMeUri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch WhatsApp for phone: $sanitizedPhone');
    }
  }
}
