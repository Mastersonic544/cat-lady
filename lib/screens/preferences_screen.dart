import 'package:flutter/material.dart';

import '../core/navigation/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../models/preferences.dart';
import '../services/score_calculator.dart';
import '../widgets/illustrated_background.dart';
import '../widgets/preference_radios.dart';
import '../widgets/press_motion.dart';
import 'results_screen.dart';

enum _Question {
  age(
    'What age range feels right?',
    'Move either end to choose an adult age range.',
  ),
  height(
    'Any height preference?',
    'Slide to set a minimum. 150 cm is the broadest choice.',
  ),
  income(
    'What’s your income preference?',
    'Choose a minimum annual income in USD, or leave it open.',
  ),
  education(
    'Does education matter to you?',
    'Choose the minimum level you’d prefer.',
  ),
  lifestyle(
    'Which habits suit you?',
    'Choose the smoking and drinking habits you’d prefer in a partner.',
  ),
  interests(
    'What would you like to share?',
    'Pick interests you’d enjoy having in common.',
  ),
  goal('What kind of relationship?', 'Choose the goal you’d like to share.');

  const _Question(this.title, this.hint);
  final String title;
  final String hint;
}

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key, required this.initial});
  final Preferences initial;

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  late Preferences _draft = widget.initial;
  int _step = 0;
  int _direction = 1;
  bool _edited = false;
  bool _openingResult = false;
  bool _confirmingReset = false;

  void _update(Preferences next) => setState(() {
    _draft = next;
    _edited = true;
  });

  void _moveTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _direction = step >= _step ? 1 : -1;
      _step = step;
    });
  }

  Future<void> _reset() async {
    if (!_edited || _confirmingReset) return;
    _confirmingReset = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Reset preferences?'),
        content: const Text(
          'This restores the broadest choices for every question.',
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
    _draft = Preferences.defaults();
    _edited = false;
    _moveTo(0);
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

  Widget _answer(_Question question, TextTheme text, Color muted) {
    final p = _draft;
    switch (question) {
      case _Question.age:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${p.minAge}–${p.maxAge} years', style: text.titleLarge),
            RangeSlider(
              values: RangeValues(p.minAge.toDouble(), p.maxAge.toDouble()),
              min: Preferences.lowestAge.toDouble(),
              max: Preferences.highestAge.toDouble(),
              divisions: Preferences.highestAge - Preferences.lowestAge,
              labels: RangeLabels('${p.minAge}', '${p.maxAge}'),
              semanticFormatterCallback: (value) => '${value.round()} years',
              onChanged: (range) => _update(
                p.copyWith(
                  minAge: range.start.round(),
                  maxAge: range.end.round(),
                ),
              ),
            ),
          ],
        );
      case _Question.height:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${p.minHeightCm} cm or taller', style: text.titleLarge),
            Slider(
              value: p.minHeightCm.toDouble(),
              min: Preferences.lowestHeightCm.toDouble(),
              max: Preferences.highestHeightCm.toDouble(),
              divisions:
                  Preferences.highestHeightCm - Preferences.lowestHeightCm,
              label: '${p.minHeightCm} cm',
              semanticFormatterCallback: (value) =>
                  '${value.round()} cm, minimum height',
              onChanged: (value) =>
                  _update(p.copyWith(minHeightCm: value.round())),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('150 cm', style: text.labelMedium?.copyWith(color: muted)),
                Text('200 cm', style: text.labelMedium?.copyWith(color: muted)),
              ],
            ),
          ],
        );
      case _Question.income:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                p.minIncome == MinIncome.any ? 'Any income' : p.minIncome.label,
                style: text.titleLarge,
              ),
            ),
            Slider(
              value: p.minIncome.index.toDouble(),
              max: (MinIncome.values.length - 1).toDouble(),
              divisions: MinIncome.values.length - 1,
              label: p.minIncome.label,
              semanticFormatterCallback: (value) =>
                  '${MinIncome.values[value.round()].label}, minimum annual income',
              onChanged: (value) => _update(
                p.copyWith(minIncome: MinIncome.values[value.round()]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final income in MinIncome.values)
                    Expanded(
                      child: Text(
                        income.label,
                        textAlign: income == MinIncome.any
                            ? TextAlign.start
                            : income == MinIncome.values.last
                            ? TextAlign.end
                            : TextAlign.center,
                        style: text.labelMedium?.copyWith(color: muted),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      case _Question.education:
        return PreferenceRadios(
          values: Education.values,
          label: (value) => value.label,
          selected: p.education,
          onChanged: (value) => _update(p.copyWith(education: value)),
        );
      case _Question.lifestyle:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Smoking', style: text.titleLarge),
            const SizedBox(height: 8),
            PreferenceRadios(
              values: SmokingPreference.values,
              label: (value) => value.label,
              selected: p.smoking,
              onChanged: (value) => _update(p.copyWith(smoking: value)),
            ),
            const SizedBox(height: 20),
            Text('Drinking', style: text.titleLarge),
            const SizedBox(height: 8),
            PreferenceRadios(
              values: DrinkingPreference.values,
              label: (value) => value.label,
              selected: p.drinking,
              onChanged: (value) => _update(p.copyWith(drinking: value)),
            ),
          ],
        );
      case _Question.interests:
        return Column(
          children: [
            for (final interest in Interest.values)
              CheckboxListTile(
                title: Text(interest.label),
                value: p.interests.contains(interest),
                contentPadding: EdgeInsets.zero,
                onChanged: (checked) =>
                    _toggleInterest(interest, checked == true),
              ),
            const SizedBox(height: 12),
            Material(
              color: AppTheme.blush,
              borderRadius: BorderRadius.circular(12),
              child: CheckboxListTile(
                title: const Text(
                  'Must share all my selected interests',
                  style: TextStyle(
                    color: AppTheme.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: p.interests.length < 2
                    ? const Text(
                        'Pick at least two interests to turn this on.',
                        style: TextStyle(color: AppTheme.muted),
                      )
                    : null,
                value: p.requireAllInterests,
                activeColor: AppTheme.rose,
                checkColor: AppTheme.paper,
                side: const BorderSide(color: AppTheme.muted, width: 1.5),
                onChanged: p.interests.length < 2
                    ? null
                    : (checked) =>
                          _update(p.copyWith(requireAllInterests: checked)),
              ),
            ),
          ],
        );
      case _Question.goal:
        return PreferenceRadios(
          values: RelationshipGoal.values,
          label: (value) => value.label,
          selected: p.relationshipGoal,
          onChanged: (value) => _update(p.copyWith(relationshipGoal: value)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = _step.isOdd;
    final theme = dark ? AppTheme.quizWine : AppTheme.light;
    final text = theme.textTheme;
    final muted = theme.colorScheme.onSurfaceVariant;
    final shownStep = _step;
    final question = _Question.values[shownStep];
    final errors = _draft.validate();
    final error = errors[question.name];
    final isFinal = question == _Question.goal;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return PopScope<void>(
      canPop: shownStep == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0) _moveTo(_step - 1);
      },
      child: Theme(
        data: theme,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Preferences'),
            leading: BackButton(
              onPressed: () {
                if (_step == 0) {
                  Navigator.pop(context);
                } else {
                  _moveTo(_step - 1);
                }
              },
            ),
            actions: [
              TextButton(
                onPressed: _edited ? _reset : null,
                child: const Text('Reset'),
              ),
            ],
          ),
          body: IllustratedBackground(
            paperTexture: dark ? PaperTexture.wine : PaperTexture.cream,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Question ${shownStep + 1} of ${_Question.values.length}',
                        style: text.labelSmall,
                      ),
                      const SizedBox(height: 8),
                      ExcludeSemantics(
                        child: LinearProgressIndicator(
                          value: (shownStep + 1) / _Question.values.length,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(question),
                    tween: Tween(begin: 1, end: 0),
                    duration: reduced
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    builder: (_, remaining, child) => Transform.translate(
                      offset: Offset(
                        _direction * remaining * 18,
                        remaining * 5,
                      ),
                      child: child,
                    ),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(24, 30, 24, 20),
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            question.title,
                            style: text.headlineMedium,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          question.hint,
                          style: text.bodyLarge?.copyWith(color: muted),
                        ),
                        const SizedBox(height: 26),
                        _answer(question, text, muted),
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(error),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: PressMotion(
                    enabled: !(_openingResult || error != null),
                    child: ElevatedButton.icon(
                      onPressed: isFinal
                          ? errors.isEmpty && !_openingResult
                                ? _calculate
                                : null
                          : error == null
                          ? () {
                              if (_step == shownStep) _moveTo(shownStep + 1);
                            }
                          : null,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      iconAlignment: IconAlignment.end,
                      label: Text(isFinal ? 'Calculate my result' : 'Next'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
