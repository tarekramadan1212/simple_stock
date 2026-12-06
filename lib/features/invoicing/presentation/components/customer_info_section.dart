import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../../../../core/constants/app_colors.dart';

class CustomerInfoSection extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController taxIdController;
  final bool isTaxInvoice;
  final ValueChanged<bool> onTaxInvoiceChanged;
  final String selectedCountryCode;
  final ValueChanged<String> onCountryCodeChanged;

  const CustomerInfoSection({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.taxIdController,
    required this.isTaxInvoice,
    required this.onTaxInvoiceChanged,
    required this.selectedCountryCode,
    required this.onCountryCodeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customer & Tax Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Customer Name (Optional)',
                prefixIcon: Icon(Icons.person_outlined),
              ),
            ),
            const SizedBox(height: 12),
            IntlPhoneField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              initialCountryCode: 'BH',
              onCountryChanged: (country) {
                onCountryCodeChanged('+${country.dialCode}');
              },
              decoration: const InputDecoration(
                labelText: 'Customer Phone Number (for WhatsApp)',
                prefixIcon: Icon(Icons.phone),
                hintText: 'e.g. 36000000',
                helperText: 'Select country code and enter phone number',
              ),
              validator: (v) {
                if (v == null || v.completeNumber.trim().isEmpty) {
                  return 'Enter customer phone number';
                }
                return null;
              },
            ),

            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('B2B / Tax Invoice'),
              subtitle: const Text('Include customer Tax ID on official invoice'),
              value: isTaxInvoice,
              activeThumbColor: AppColors.primary,
              onChanged: onTaxInvoiceChanged,
            ),
            if (isTaxInvoice) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: taxIdController,
                decoration: const InputDecoration(
                  labelText: 'Customer Tax Identification Number',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) {
                  if (isTaxInvoice && (v == null || v.trim().isEmpty)) {
                    return 'Enter customer Tax ID for B2B invoice';
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
