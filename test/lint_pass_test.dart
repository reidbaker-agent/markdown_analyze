// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:markdown_analyze/src/analyzer.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('resolveDartExecutable', () {
    late Directory temp;
    setUp(() => temp = Directory.systemTemp.createTempSync('md_dart_exe_'));
    tearDown(() => temp.deleteSync(recursive: true));

    final dartName = Platform.isWindows ? 'dart.exe' : 'dart';

    test('uses the dart beside the running executable', () {
      final dart = File(p.join(temp.path, dartName))..createSync();
      expect(
        resolveDartExecutable(resolvedExecutable: p.join(temp.path, 'dartvm')),
        dart.path,
      );
    });

    test('falls back to dart on PATH with no SDK beside it', () {
      expect(
        resolveDartExecutable(
          resolvedExecutable: p.join(temp.path, 'my_compiled_tool'),
        ),
        'dart',
      );
    });

    test('finds a dart for the running test', () {
      final dart = resolveDartExecutable();
      expect(dart, isNot('dart'));
      expect(File(dart).existsSync(), isTrue);
    });
  });

  group('decodeDartAnalyzeDiagnostics', () {
    List<Map<String, Object?>> decode(
      String stdout, {
      int exitCode = 0,
      String stderr = '',
    }) => decodeDartAnalyzeDiagnostics(
      ProcessResult(0, exitCode, stdout, stderr),
      executable: 'dart',
      arguments: const ['analyze', '--format=json', '/tmp/x'],
    );

    test('returns the diagnostics of the JSON report', () {
      final diagnostics = decode(
        'Analyzing x...\n'
        '{"version":1,"diagnostics":[{"code":"avoid_print","type":"LINT"}]}\n',
        exitCode: 1,
      );
      expect(diagnostics, [
        {'code': 'avoid_print', 'type': 'LINT'},
      ]);
    });

    test('returns no diagnostics for an empty report', () {
      expect(decode('{"version":1,"diagnostics":[]}\n'), isEmpty);
    });

    test('throws when the output has no report', () {
      expect(
        () => decode(
          '',
          exitCode: 64,
          stderr: "Directory or file doesn't exist: /tmp/x",
        ),
        throwsA(
          isA<ProcessException>()
              .having((e) => e.errorCode, 'errorCode', 64)
              .having((e) => e.message, 'message', contains("doesn't exist")),
        ),
      );
    });

    test('throws when the output has only non-report JSON lines', () {
      expect(
        () => decode('{not json\n{"version":1}\n', exitCode: 255),
        throwsA(isA<ProcessException>()),
      );
    });
  });
}
