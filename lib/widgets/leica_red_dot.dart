import 'package:flutter/material.dart';
import '../constants.dart';

class LeicaRedDot extends StatelessWidget {
  final double size;
  const LeicaRedDot({super.key, this.size = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(AppConstants.leicaRed),
        shape: BoxShape.circle,
      ),
    );
  }
}
