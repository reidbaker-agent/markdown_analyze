// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:markdown_analyze/markdown_analyze.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Runs the analyzer over the fixtures in `test/fixtures/`.
///
/// See `test/fixtures/README.md` for the real-repository case behind each
/// fixture.
void main() {
  final fallbackConfigPath = p.normalize(
    p.absolute('.dart_tool/package_config.json'),
  );

  // Runs with only [ambientImports], replacing the default ambient imports,
  // so each fixture controls what resolves.
  Future<MarkdownAnalysisResult> analyzeFixture(
    String name, {
    List<String> ambientImports = const [],
  }) {
    final root = p.normalize(p.absolute('test', 'fixtures', name));
    final analyzer = MarkdownDartAnalyzer(
      config: MarkdownAnalyzeConfig(
        fallbackPackageConfigPath: fallbackConfigPath,
        ambientImports: ambientImports,
      ),
    );
    return analyzer.analyzeDirectory(contextRoot: root, markdownRoot: root);
  }

  test(
    'counts marked blocks that fail analysis instead of reporting them',
    () async {
      final result = await analyzeFixture('expected_errors');

      expect(result.totalBlocks, 4);
      // The Mouse block is marked, but its only error is an unresolved
      // placeholder type, which is ignored, so it is not verified.
      expect(result.verifiedExpectedErrorBlocks, 2);
      expect([for (final d in result.diagnostics) d.describe()], isEmpty);
    },
  );

  test('reports nothing for an unresolved StatelessWidget superclass, '
      'but still reports real errors', () async {
    final result = await analyzeFixture('flutter_widgets');

    expect(result.totalBlocks, 2);
    expect(
      [for (final d in result.diagnostics) (d.block.startLine, d.code)],
      [(24, 'return_of_invalid_type')],
    );
  });

  group('ambient imports', () {
    test('resolve in blocks that do not import them', () async {
      final result = await analyzeFixture(
        'ambient_imports',
        ambientImports: const ["import 'package:args/args.dart';"],
      );

      expect(result.totalBlocks, 2);
      // The second block assigns an ArgParser to an int, which is only an
      // error if `ArgParser` resolved to package:args.
      expect(
        [for (final d in result.diagnostics) (d.block.startLine, d.code)],
        [(8, 'invalid_assignment')],
      );
    });

    test(
      'leave an unresolved class ignored when none are configured',
      () async {
        final result = await analyzeFixture('ambient_imports');

        expect(result.totalBlocks, 2);
        expect([for (final d in result.diagnostics) d.describe()], isEmpty);
      },
    );
  });
}
