import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Special dropdown value used when the admin chooses to enter a custom age group.
const String kCustomAgeGroupValue = '__custom_age_group__';

/// Reusable form field that lets the admin select an existing age group
/// or manually type a new age group when it is not in the list.
class AgeGroupSelectorField extends StatelessWidget {
  final List<String> ageGroups;
  final String selectedAgeGroup;
  final bool isCustomMode;
  final TextEditingController customController;
  final ValueChanged<String> onExistingSelected;
  final VoidCallback onCustomModeSelected;
  final Color accentColor;
  final String label;

  const AgeGroupSelectorField({
    super.key,
    required this.ageGroups,
    required this.selectedAgeGroup,
    required this.isCustomMode,
    required this.customController,
    required this.onExistingSelected,
    required this.onCustomModeSelected,
    this.accentColor = AppColors.modalBorder,
    this.label = 'الفئة العمرية:',
  });

  @override
  Widget build(BuildContext context) {
    final List<String> uniqueGroups = [];
    final Set<String> seenLower = {};
    for (final group in ageGroups) {
      final trimmed = group.trim();
      if (trimmed.isNotEmpty && seenLower.add(trimmed.toLowerCase())) {
        uniqueGroups.add(trimmed);
      }
    }

    final bool hasMatch = uniqueGroups.contains(selectedAgeGroup);
    final String dropdownValue = isCustomMode || uniqueGroups.isEmpty
        ? kCustomAgeGroupValue
        : (hasMatch ? selectedAgeGroup : uniqueGroups.first);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: accentColor,
              ),
              onPressed: isCustomMode
                  ? () {
                      final fallback = hasMatch
                          ? selectedAgeGroup
                          : (uniqueGroups.isNotEmpty ? uniqueGroups.first : '');
                      if (fallback.isNotEmpty) {
                        onExistingSelected(fallback);
                      }
                    }
                  : onCustomModeSelected,
              icon: Icon(
                isCustomMode ? Icons.list_alt_rounded : Icons.add_circle_outline,
                size: 16,
              ),
              label: Text(
                isCustomMode ? 'اختيار من القائمة' : 'إضافة فئة جديدة',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey('age_group_dropdown_$dropdownValue'),
          initialValue: dropdownValue,
          isExpanded: true,
          dropdownColor: Colors.white,
          items: [
            ...uniqueGroups.map(
              (group) => DropdownMenuItem<String>(
                value: group,
                child: Text(group, style: const TextStyle(fontSize: 13)),
              ),
            ),
            DropdownMenuItem<String>(
              value: kCustomAgeGroupValue,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_circle_outline, size: 16, color: accentColor),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'إضافة فئة عمرية جديدة...',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          onChanged: (val) {
            if (val == null) return;
            if (val == kCustomAgeGroupValue) {
              onCustomModeSelected();
            } else {
              onExistingSelected(val);
            }
          },
          decoration: _inputDecoration(),
        ),
        if (isCustomMode) ...[
          const SizedBox(height: 10),
          TextFormField(
            controller: customController,
            autofocus: true,
            textAlign: TextAlign.right,
            decoration: _inputDecoration(
              hintText: 'اكتب اسم الفئة العمرية الجديدة (مثال: KG3)',
            ),
            validator: (val) {
              if (!isCustomMode) return null;
              if (val == null || val.trim().isEmpty) {
                return 'برجاء إدخال الفئة العمرية الجديدة';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }

  InputDecoration _inputDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 12, color: Colors.black38),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.black26),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.black26),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: accentColor),
      ),
    );
  }
}
