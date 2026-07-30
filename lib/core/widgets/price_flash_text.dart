import 'package:flutter/material.dart';

class PriceFlashText extends StatelessWidget {
  final double price;
  final int tickDirection;
  final TextStyle style;

  const PriceFlashText({
    super.key,
    required this.price,
    required this.tickDirection,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      price.toStringAsFixed(2),
      style: style,
    );
  }
}
