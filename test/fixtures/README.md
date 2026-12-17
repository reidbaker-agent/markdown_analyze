# Test fixtures

Each directory holds one small Markdown file that reproduces a case first seen
in a real skills repository. `test/fixtures_test.dart` runs the analyzer over
each directory. The blocks are written for these tests, modeled on the
upstream files listed below, so the tests don't depend on a local checkout.

| Directory | Case | Modeled on |
| --- | --- | --- |
| `expected_errors/` | Blocks marked as failing analysis are counted, not reported, and only when they really fail. | `dart-lang/skills` `skills/dart-fix-runtime-errors/SKILL.md` |
| `flutter_widgets/` | A `StatelessWidget` without `package:flutter` in the package config reports nothing for the unresolved superclass or the diagnostics it causes. | `flutter/skills` `skills/flutter-build-responsive-layout/SKILL.md` |
| `ambient_imports/` | Consumer-configured imports resolve in blocks that don't import them. | `google/skills_lint.dart` `README.md` |

The blocks with real errors in these files are intentional, so running the
`markdown_analyze` command over the whole repository reports them. The command
has no exclude option yet; a self-lint must leave `test/fixtures/` out, for
example by adding `'fixtures'` to
`MarkdownAnalyzeConfig.excludedPathSegments`, which matches folder names.
