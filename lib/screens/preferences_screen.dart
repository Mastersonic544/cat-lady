import 'package:flutter/material.dart';

import '../core/navigation/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../models/preferences.dart';
import '../services/score_calculator.dart';
import '../widgets/illustrated_background.dart';
import '../widgets/preference_section.dart';
import 'results_screen.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key, required this.initial});
  final Preferences initial;

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  late Preferences _draft = widget.initial;
  late final _nickname = TextEditingController(text: _draft.nickname);
  bool _edited = false;
  bool _openingResult = false;
  bool _confirmingReset = false;

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  void _update(Preferences next) => setState(() {
    _draft = next;
    _edited = true;
  });

  Future<void> _reset() async {
    if (!_edited || _confirmingReset) return;
    _confirmingReset = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Reset preferences?'),
        content: const Text(
          'This clears your nickname and restores the broadest choices.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    _confirmingReset = false;
    if (confirmed != true) return;
    _nickname.clear();
    setState(() {
      _draft = Preferences.defaults();
      _edited = false;
    });
  }

  Future<void> _calculate() async {
    if (_openingResult || _draft.validate().isNotEmpty) return;
    FocusScope.of(context).unfocus();
    final snapshot = _draft;
    final result = const ScoreCalculator().calculate(snapshot);
    setState(() => _openingResult = true);
    await AppRoutes.push(
      context,
      AppRoutes.results,
      ResultsScreen(preferences: snapshot, result: result),
    );
    if (mounted) setState(() => _openingResult = false);
  }

  void _toggleInterest(Interest interest, bool checked) {
    final interests = {..._draft.interests};
    if (checked) {
      interests.add(interest);
    } else {
      interests.remove(interest);
    }
    _update(
      _draft.copyWith(
        interests: interests,
        requireAllInterests:
            _draft.requireAllInterests && interests.length >= 2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = _draft;
    final errors = p.validate();
    final validCriteria =
        6 - errors.keys.where((key) => key != 'nickname').length;
    final chosenInterests = Interest.values
        .where(p.interests.contains)
        .map((item) => item.label)
        .join(', ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preferences'),
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        actions: [
          TextButton(
            onPressed: _edited ? _reset : null,
            child: const Text('Reset'),
          ),
        ],
      ),
      body: IllustratedBackground(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          children: [
            Semantics(
              header: true,
              child: Text('Build your ideal guy', style: text.headlineMedium),
            ),
            const SizedBox(height: 8),
            const Text('Start broad or get specific. Any choice is fine.'),
            const SizedBox(height: 14),
            Text('$validCriteria of 6 criteria ready', style: text.labelSmall),
            const SizedBox(height: 7),
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: validCriteria / 6,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: _nickname,
              maxLength: Preferences.nicknameLimit,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Nickname (optional)',
                errorText: errors['nickname'],
              ),
              onChanged: (value) => _update(p.copyWith(nickname: value)),
            ),
            const SizedBox(height: 12),
            PreferenceSection(
              title: 'Partner age',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${p.minAge}–${p.maxAge} years',
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  RangeSlider(
                    values: RangeValues(
                      p.minAge.toDouble(),
                      p.maxAge.toDouble(),
                    ),
                    min: Preferences.lowestAge.toDouble(),
                    max: Preferences.highestAge.toDouble(),
                    divisions: 62,
                    labels: RangeLabels('${p.minAge}', '${p.maxAge}'),
                    semanticFormatterCallback: (value) =>
                        '${value.round()} years',
                    onChanged: (range) => _update(
                      p.copyWith(
                        minAge: range.start.round(),
                        maxAge: range.end.round(),
                      ),
                    ),
                  ),
                  if (errors['age'] case final error?) Text(error),
                ],
              ),
            ),
            PreferenceSection(
              title: 'Minimum height',
              child: PreferenceRadios(
                values: MinHeight.values,
                label: (value) => value.label,
                selected: p.minHeight,
                onChanged: (value) => _update(p.copyWith(minHeight: value)),
              ),
            ),
            PreferenceSection(
              title: 'Minimum annual income',
              description: 'Amounts are in USD.',
              child: PreferenceRadios(
                values: MinIncome.values,
                label: (value) => value.label,
                selected: p.minIncome,
                onChanged: (value) => _update(p.copyWith(minIncome: value)),
              ),
            ),
            PreferenceSection(
              title: 'Education',
              child: PreferenceRadios(
                values: Education.values,
                label: (value) => value.label,
                selected: p.education,
                onChanged: (value) => _update(p.copyWith(education: value)),
              ),
            ),
            PreferenceSection(
              title: 'Lifestyle & interests',
              child: Column(
                children: [
                  for (final interest in Interest.values)
                    CheckboxListTile(
                      title: Text(interest.label),
                      value: p.interests.contains(interest),
                      contentPadding: EdgeInsets.zero,
                      onChanged: (checked) =>
                          _toggleInterest(interest, checked == true),
                    ),
                  CheckboxListTile(
                    title: const Text('Must share all my selected interests'),
                    subtitle: p.interests.length < 2
                        ? const Text(
                            'Choose at least two interests to enable this.',
                          )
                        : null,
                    value: p.requireAllInterests,
                    contentPadding: EdgeInsets.zero,
                    onChanged: p.interests.length < 2
                        ? null
                        : (checked) =>
                              _update(p.copyWith(requireAllInterests: checked)),
                  ),
                  if (errors['interests'] case final error?) Text(error),
                ],
              ),
            ),
            PreferenceSection(
              title: 'Relationship goals',
              child: PreferenceRadios(
                values: RelationshipGoal.values,
                label: (value) => value.label,
                selected: p.relationshipGoal,
                onChanged: (value) =>
                    _update(p.copyWith(relationshipGoal: value)),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.paleSage,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text('Your checklist', style: text.titleLarge),
                  ),
                  const SizedBox(height: 8),
                  if (p.nickname.isNotEmpty) Text('Nickname: ${p.nickname}'),
                  Text('Age: ${p.minAge}–${p.maxAge}'),
                  Text('Height: ${p.minHeight.label}'),
                  Text('Income: ${p.minIncome.label}'),
                  Text('Education: ${p.education.label}'),
                  Text(
                    'Interests: ${chosenInterests.isEmpty ? 'Any' : chosenInterests}${p.requireAllInterests ? ' (require all)' : ''}',
                  ),
                  Text('Goal: ${p.relationshipGoal.label}'),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: errors.isEmpty && !_openingResult ? _calculate : null,
              icon: const Icon(Icons.arrow_forward_rounded),
              iconAlignment: IconAlignment.end,
              label: const Text('Calculate my result'),
            ),
          ],
        ),
      ),
    );
  }
}
