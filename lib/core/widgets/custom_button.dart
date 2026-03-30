import 'package:flutter/material.dart';

enum ButtonType { filled, outlined }

class CustomButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color textColor;
  final double borderRadius;
  final ButtonType buttonType;
  final Color borderColor;

  const CustomButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.backgroundColor = Colors.white,
    this.textColor = const Color(0xFF201F1F),
    this.borderRadius = 80,
    this.buttonType = ButtonType.filled,
    this.borderColor = const Color(0xFFFFFFFF),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double width = constraints.maxWidth * 1.0;
        double height = 54;

        return GestureDetector(
          onTap: onPressed,
          child: Container(
            width: width,
            height: height,
            padding:
                EdgeInsets.symmetric(horizontal: width * 0.05), // 5% padding
            decoration: ShapeDecoration(
              color: buttonType == ButtonType.filled
                  ? backgroundColor
                  : Colors.transparent,
              shape: RoundedRectangleBorder(
                side: buttonType == ButtonType.outlined
                    ? BorderSide(width: 1, color: borderColor)
                    : BorderSide.none,
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
            child: Center(
              child: child
            ),
          ),
        );
      },
    );
  }
}
