import 'package:arabic_tour/core/theme/colors.dart';
import 'package:flutter/material.dart';

class FilterDropdownOption<T> {
  final T value;
  final String label;
  final IconData? icon;

  const FilterDropdownOption({
    required this.value,
    required this.label,
    this.icon,
  });
}

class CustomFilterDropdown<T> extends StatelessWidget {
  final T value;
  final T? defaultValue;
  final List<FilterDropdownOption<T>> items;
  final ValueChanged<T> onChanged;
  final Color activeColor;
  final String tooltip;

  const CustomFilterDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.defaultValue,
    this.activeColor = AppColors.forestGreen,
    this.tooltip = 'Filter',
  });

  bool get _isFiltered => defaultValue != null && value != defaultValue;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      tooltip: tooltip,
      initialValue: value,
      onSelected: onChanged,
      offset: const Offset(0, 52),
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      itemBuilder: (context) {
        return items.map((option) {
          final isSelected = option.value == value;
          return PopupMenuItem<T>(
            value: option.value,
            height: 42,
            child: Row(
              children: [
                if (option.icon != null) ...[
                  Icon(
                    option.icon,
                    size: 18,
                    color: isSelected ? activeColor : Colors.black54,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? activeColor : Colors.black87,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: activeColor,
                  ),
              ],
            ),
          );
        }).toList();
      },
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: _isFiltered ? activeColor : Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.tune_rounded,
              size: 21,
              color: _isFiltered ? Colors.white : const Color(0xFF2B1817),
            ),
            if (_isFiltered)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD700),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}