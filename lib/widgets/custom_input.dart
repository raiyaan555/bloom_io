import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/colors.dart';
import '../utils/formatter.dart'; // Use IndianFormatter here

class CustomInput extends StatefulWidget {
  final String label;
  final String? prefix;
  final String? suffix;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool isCurrency;
  final String? Function(String?)? validator;

  const CustomInput({
    super.key,
    required this.label,
    required this.controller,
    this.prefix,
    this.suffix,
    this.keyboardType = TextInputType.text,
    this.isCurrency = false,
    this.validator,
  });

  @override
  State<CustomInput> createState() => _CustomInputState();
}

class _CustomInputState extends State<CustomInput> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: screenWidth * 0.035,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: screenHeight * 0.01),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            border: Border.all(
              color: _isFocused ? AppColors.inputFocused : AppColors.inputBorder,
              width: 1.5,
            ),
            boxShadow: _isFocused
                ? [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ]
                : null,
          ),
          child: Focus(
            onFocusChange: (focused) {
              setState(() {
                _isFocused = focused;
              });
            },
            child: TextFormField(
              controller: widget.controller,
              keyboardType: widget.keyboardType,
              validator: widget.validator,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: screenWidth * 0.05,
                fontWeight: FontWeight.w500,
              ),
              inputFormatters: widget.isCurrency
                  ? [
                FilteringTextInputFormatter.digitsOnly,
                IndianCurrencyInputFormatter(),
              ]
                  : null,
              decoration: InputDecoration(
                prefixText: widget.prefix,
                suffixText: widget.suffix,
                prefixStyle: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: screenWidth * 0.04,
                ),
                suffixStyle: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: screenWidth * 0.04,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenHeight * 0.018,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Formatter that formats numbers in Indian style as the user types
class IndianCurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return TextEditingValue(text: '', selection: TextSelection.collapsed(offset: 0));

    String formatted = _formatIndian(digitsOnly);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _formatIndian(String digits) {
    int len = digits.length;
    if (len <= 3) return digits;

    String last3 = digits.substring(len - 3);
    String remaining = digits.substring(0, len - 3);

    // Split remaining digits in pairs from the right
    List<String> pairs = [];
    while (remaining.length > 2) {
      pairs.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) pairs.insert(0, remaining);

    return pairs.join(',') + ',' + last3;
  }
}

