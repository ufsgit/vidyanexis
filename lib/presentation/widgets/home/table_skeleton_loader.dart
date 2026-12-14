import 'package:flutter/material.dart';

/// Animated skeleton placeholder for table rows and mobile cards while data loads.
class TableSkeletonLoader extends StatefulWidget {
  final int rowCount;
  final double rowHeight;
  final bool showAvatar;
  final bool isMobileCard;

  const TableSkeletonLoader({
    super.key,
    this.rowCount = 10,
    this.rowHeight = 52.0,
    this.showAvatar = true,
    this.isMobileCard = false,
  });

  @override
  State<TableSkeletonLoader> createState() => _TableSkeletonLoaderState();
}

class _TableSkeletonLoaderState extends State<TableSkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final shimmerColor = Color.lerp(
          const Color(0xFFE2E8F0),
          const Color(0xFFF1F5F9),
          _controller.value,
        )!;

        if (widget.isMobileCard) {
          return ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            itemCount: widget.rowCount,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, __) => _buildMobileSkeletonCard(shimmerColor),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.rowCount,
          itemBuilder: (_, index) => _buildTableSkeletonRow(shimmerColor, index),
        );
      },
    );
  }

  Widget _buildTableSkeletonRow(Color shimmerColor, int index) {
    return Container(
      height: widget.rowHeight,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: index.isEven ? Colors.white : const Color(0xFFFAFBFD),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFF1F5F9)),
        ),
      ),
      child: Row(
        children: [
          if (widget.showAvatar) ...[
            _box(shimmerColor, width: 28, height: 28, radius: 8),
            const SizedBox(width: 12),
            Expanded(flex: 3, child: _box(shimmerColor, height: 14)),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _box(shimmerColor, height: 12)),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _box(shimmerColor, height: 24, radius: 6)),
          ] else ...[
            Expanded(flex: 2, child: _box(shimmerColor, height: 12)),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _box(shimmerColor, height: 24, radius: 6)),
            const SizedBox(width: 16),
            Expanded(flex: 3, child: _box(shimmerColor, height: 12)),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _box(shimmerColor, height: 24, radius: 6)),
          ],
        ],
      ),
    );
  }

  Widget _buildMobileSkeletonCard(Color shimmerColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _box(shimmerColor, width: 32, height: 32, radius: 8),
              const SizedBox(width: 10),
              Expanded(child: _box(shimmerColor, height: 14)),
              const SizedBox(width: 12),
              _box(shimmerColor, width: 72, height: 24, radius: 6),
            ],
          ),
          const SizedBox(height: 10),
          _box(shimmerColor, width: 180, height: 12),
          const SizedBox(height: 6),
          _box(shimmerColor, width: 120, height: 12),
        ],
      ),
    );
  }

  Widget _box(
    Color color, {
    double? width,
    required double height,
    double radius = 6,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
