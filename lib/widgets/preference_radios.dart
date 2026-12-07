import 'package:flutter/material.dart';

class PreferenceRadios<T extends Enum> extends StatelessWidget {
  const PreferenceRadios({
    super.key,
    required this.values,
    required this.label,
    required this.selected,
    required this.onChanged,
  });
  final List<T> values;
  final String Function(T) label;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: selected,
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
    child: Column(
      children: [
        for (final value in values)
          AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 190),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: selected == value
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: .13)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: RadioListTile<T>(
                title: Text(label(value)),
                value: value,
                selected: selected == value,
                controlAffinity: ListTileControlAffinity.leading,
                minTileHeight: 48,
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
