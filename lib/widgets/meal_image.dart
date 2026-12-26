import 'package:flutter/material.dart';

class MealImage extends StatelessWidget {
  const MealImage({
    super.key,
    required this.url,
    required this.title,
    required this.height,
    this.borderRadius = BorderRadius.zero,
  });

  final String url;
  final String title;
  final double height;
  final BorderRadius borderRadius;

  static const List<Color> _fallbackSwatches = [
    Color(0xFF9A3412),
    Color(0xFF4D7C0F),
    Color(0xFF78350F),
    Color(0xFF0F766E),
    Color(0xFF881337),
  ];

  Color _colorForTitle(String text) {
    final hash = text.codeUnits.fold<int>(0, (acc, c) => acc + c);
    return _fallbackSwatches[hash % _fallbackSwatches.length];
  }

  @override
  Widget build(BuildContext context) {
    final fallbackColor = _colorForTitle(title);

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              color: fallbackColor.withValues(alpha: 0.14),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          },
          errorBuilder: (context, _, __) {
            return Container(
              color: fallbackColor.withValues(alpha: 0.16),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.restaurant_menu_rounded,
                    size: 32,
                    color: fallbackColor,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: fallbackColor,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
