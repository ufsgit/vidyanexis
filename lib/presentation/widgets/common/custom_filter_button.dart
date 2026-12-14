import 'package:flutter/material.dart';
import 'package:vidyanexis/constants/app_colors.dart';

class CustomFilterButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isFilter;

  const CustomFilterButton({
    super.key,
    required this.onPressed,
    this.isFilter = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Filter',
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          width: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: isFilter
                ? const Color(0xFF0052FF).withValues(alpha: 0.1)
                : Colors.white,
            border: Border.all(
              color: isFilter
                  ? const Color(0xFF0052FF)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Icon(
            Icons.tune_rounded,
            size: 18,
            color: isFilter
                ? const Color(0xFF0052FF)
                : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}
