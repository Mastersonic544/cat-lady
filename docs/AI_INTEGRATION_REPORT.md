# AI Integration Report

The cases below document development assistance on 7 December 2026. The revised app follows project-owner feedback on the quiz flow, income input, motion, color and copy. The project owner approved the Android audit build before the submission was prepared. Peer contributions have not been inferred.

## Case 1 — Scoring implementation

- Tool and date — OpenAI coding assistant, 7 December 2026. The workspace did not expose the model identifier.
- Exact prompt — [Kickoff prompt, section 2](ai_evidence/kickoff_prompt.txt). [Project specification, sections 5–6](project_specification.md).
- Evidence — [First implementation snapshots](ai_evidence/scoring/) were copied before formatting and subsequent changes. Tests cover the worked example, the strictest allowed inputs, invalid bounds, every bag threshold, tier boundaries, monotonicity and immutable collections.
- Critical evaluation — Integer tenths preserve the exact complementary total. At the strictest legal input the visible match is 0.1%. The scores express the supplied design weights.
- Student review and refinements — Pending. Record reviewer, date, what changed, why, and a before/after excerpt or commit link.
- Verification — See [validation results](VALIDATION.md) for observed checks.

## Case 2 — Screens, state and interactions

- Tool and date — OpenAI coding assistant, 7 December 2026.
- Exact prompt — [Kickoff prompt, sections 3 and 5](ai_evidence/kickoff_prompt.txt). [Project specification, sections 3–5](project_specification.md).
- Evidence — [First navigation and screen snapshots](ai_evidence/navigation/) were captured before formatting and UI corrections.
- Critical evaluation — The first widget run exposed a nonnumeric accessibility value on the progress indicator and hidden Material ink effects behind selected-radio backgrounds. The revision keeps progress as accessible text, excludes the redundant decorative bar from semantics, and gives each animated radio row a Material surface. Later feedback led to seven focused questions, height and income sliders, alternating paper backgrounds, a shorter Home-to-Results flow, removal of the nickname field and gentle idle animations.
- Student review and refinements — Pending. Record reviewer, date, actual edits and platform findings.
- Verification — See [validation results](VALIDATION.md) and [screenshot report](APPLICATION_SCREENSHOTS_REPORT.md).

## Case 3 — Illustration pipeline

- Tool and date — OpenAI image generation, 7 December 2026.
- Exact prompts and references — [Exact generation prompts](ai_evidence/image_prompts.md), including the hero reference for the mascot family and the cream paper reference for the later dark pattern.
- Raw and delivered work — [Unmodified originals](ai_evidence/artwork/) and [mobile asset bundle](../assets/). The first Open and Selective variants introduced props and were replaced with isolated poses. Transparent artwork was checked on light and dark backgrounds, then fitted to the specified canvas. Launcher sizes were generated from the opaque icon source. The first dark paper leaned brown-purple. A second generation moved the center toward burgundy with a grape undertone.
- Student review and refinements — Pending. Record actual inspection at app size and any redrawing or replacement decisions.
