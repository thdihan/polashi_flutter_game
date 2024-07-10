import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.backgroundColor = const Color(
        0xFFB8860B), // Default solid background color (Yellow900 equivalent)
    this.shadowColor = Colors.black54, // Default shadow color
    this.textColor = Colors.white, // Default text color
  });

  final String label;
  final void Function()? onPressed;
  final Color backgroundColor;
  final Color shadowColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              offset: Offset(4, 4),
              blurRadius: 8,
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors
                .yellow.shade900, // Makes the button background transparent
            shadowColor:
                Colors.transparent, // Removes the default button shadow
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: textColor,
              fontFamily:
                  'Stylish', // Use a historical or mythological style font
              shadows: [
                Shadow(
                  color: shadowColor,
                  offset: Offset(2, 2),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
