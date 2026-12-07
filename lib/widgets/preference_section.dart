import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class PreferenceSection extends StatelessWidget {
  const PreferenceSection({
    super.key,
    required this.title,
    required this.child,
    this.description,
  });
  final String title;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (description case final hint?)
          Padding(padding: const EdgeInsets.only(top: 5), child: Text(hint)),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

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
                  ? AppTheme.blush.withValues(alpha: .55)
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
