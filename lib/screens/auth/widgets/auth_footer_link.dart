import 'package:flutter/material.dart';

class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.prefixText,
    required this.actionText,
    required this.onTap,
    this.center = true,
  });

  final String prefixText;
  final String actionText;
  final VoidCallback onTap;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final link = RichText(
      text: TextSpan(
        style: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
          fontSize: 15,
        ),
        children: [
          TextSpan(
            text: prefixText,
            style: const TextStyle(color: Colors.black87),
          ),
          TextSpan(
            text: actionText,
            style: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    final button = TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: link,
    );

    return center ? Center(child: button) : button;
  }
}
