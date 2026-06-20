import 'package:flutter/material.dart';

class ColorSelector extends StatelessWidget {
  final List<Map<String, dynamic>> colors;
  final String? selectedColor;
  final ValueChanged<String> onSelected;

  const ColorSelector({
    super.key,
    required this.colors,
    this.selectedColor,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      children: colors.map((colorMap) {
        final name = colorMap['name'] as String;
        final hex = colorMap['hex'] as String;
        final color = Color(int.parse(hex.replaceFirst('#', '0xFF')));
        final isSelected = name == selectedColor;

        return GestureDetector(
          onTap: () => onSelected(name),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                name,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
