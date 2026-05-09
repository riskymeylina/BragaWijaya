import 'package:flutter/material.dart';
import 'purchase_theme.dart';

class PaymentMethodSelector extends StatefulWidget {
  const PaymentMethodSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final String selected;
  final Function(String) onChanged;

  @override
  State<PaymentMethodSelector> createState() => _PaymentMethodSelectorState();
}

class _PaymentMethodSelectorState extends State<PaymentMethodSelector> {
  static const List<Map<String, dynamic>> _methods = [
    {
      'id': 'KPR',
      'title': 'KPR / Mortgage',
      'badge': 'Bank',
      'icon': Icons.account_balance_rounded,
    },
    {
      'id': 'Cash',
      'title': 'Cash Payment',
      'badge': 'Full',
      'icon': Icons.payments_rounded,
    },
    {
      'id': 'Cash Bertahap',
      'title': 'Cash Bertahap',
      'badge': 'Plan',
      'icon': Icons.calendar_month_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _methods.map((method) {
        final isSelected = widget.selected == method['id'];

        return Padding(
          padding: const EdgeInsets.only(bottom: PurchaseTheme.spacing10),
          child: InkWell(
            borderRadius: BorderRadius.circular(PurchaseTheme.radiusMedium),
            onTap: () => widget.onChanged(method['id']),
            child: AnimatedContainer(
              duration: PurchaseTheme.durationShort,
              padding: const EdgeInsets.symmetric(
                horizontal: PurchaseTheme.spacing12,
                vertical: PurchaseTheme.spacing12,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? PurchaseTheme.paymentSelectedBg
                    : PurchaseTheme.cardBackground,
                borderRadius: BorderRadius.circular(PurchaseTheme.radiusMedium),
                border: Border.all(
                  color: isSelected
                      ? PurchaseTheme.success.withOpacity(0.28)
                      : PurchaseTheme.dividerColor,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected
                        ? PurchaseTheme.success
                        : const Color(0xFFB8B8B8),
                    size: 20,
                  ),
                  const SizedBox(width: PurchaseTheme.spacing10),
                  Expanded(
                    child: Text(
                      method['title'],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF303030),
                        fontFamily: 'TomatoGrotesk',
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: PurchaseTheme.dividerColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          method['icon'],
                          size: 13,
                          color: isSelected
                              ? PurchaseTheme.navy
                              : const Color(0xFF8A8A8A),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          method['badge'],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? PurchaseTheme.navy
                                : const Color(0xFF8A8A8A),
                            fontFamily: 'TomatoGrotesk',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
