// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:markdown_analyze/markdown_analyze.dart';
import 'package:test/test.dart';

/// Fence handling follows CommonMark 0.31 section 4.5 (fenced code blocks).
void main() {
  group('extractMarkdownDartBlocks fences', () {
    test('a closing fence longer than the opening fence closes the block', () {
      const md = '''
```dart
final a = 1;
````

```dart
final b = 2;
```
''';
      final blocks = extractMarkdownDartBlocks('README.md', md);
      expect(blocks.map((b) => b.code), ['final a = 1;', 'final b = 2;']);
      expect(blocks.first.startLine, 2);
      expect(blocks.first.endLine, 2);
    });

    test('a shorter fence inside a longer dart fence is code', () {
      const md = '''
````dart
const doc = r\'\'\'
```
\'\'\';
````
''';
      final blocks = extractMarkdownDartBlocks('README.md', md);
      expect(blocks, hasLength(1));
      expect(blocks.single.code, "const doc = r'''\n```\n''';");
    });

    test('a fence of the other character does not close the block', () {
      const md = '''
~~~dart
final a = 1;
```
final b = 2;
~~~
''';
      final blocks = extractMarkdownDartBlocks('README.md', md);
      expect(blocks.single.code, 'final a = 1;\n```\nfinal b = 2;');
    });

    test('a fence line with trailing text does not close the block', () {
      const md = '''
```dart
final a = 1;
``` not a close
```
''';
      final blocks = extractMarkdownDartBlocks('README.md', md);
      expect(blocks.single.code, 'final a = 1;\n``` not a close');
    });

    test('a longer close also ends a non-dart fence', () {
      const md = '''
```text
plain text
`````

```dart
final b = 2;
```
''';
      final blocks = extractMarkdownDartBlocks('README.md', md);
      expect(blocks.single.code, 'final b = 2;');
    });

    test('a backtick line whose info string has a backtick is not a fence', () {
      const md = '''
```dart``` blocks are analyzed.

```dart
final b = 2;
```
''';
      final blocks = extractMarkdownDartBlocks('README.md', md);
      expect(blocks.single.code, 'final b = 2;');
      expect(blocks.single.startLine, 4);
    });

    test('a tilde fence may have backticks in its info string', () {
      const md = '''
~~~dart title="`main`"
final a = 1;
~~~
''';
      final blocks = extractMarkdownDartBlocks('README.md', md);
      expect(blocks.single.code, 'final a = 1;');
    });

    test('an unclosed dart fence runs to the end of the document', () {
      const md = '''
Intro.

```dart
final a = 1;
final b = 2;
''';
      final blocks = extractMarkdownDartBlocks('README.md', md);
      expect(blocks, hasLength(1));
      expect(blocks.single.code, 'final a = 1;\nfinal b = 2;');
      expect(blocks.single.startLine, 4);
      expect(blocks.single.endLine, 5);
    });

    test('an unclosed dart fence on the last line has no block', () {
      expect(extractMarkdownDartBlocks('README.md', 'text\n```dart'), isEmpty);
    });
  });
}
