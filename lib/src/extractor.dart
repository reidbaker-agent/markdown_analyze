// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'models.dart';

/// Extracts fenced `dart` code blocks from Markdown [content] while tracking
/// outer non-Dart fences (such as ````markdown) so nested example fences are
/// not misparsed.
///
/// Fences follow CommonMark 0.31 section 4.5: a closing fence uses the same
/// character as the opening fence and is at least as long, a backtick fence's
/// info string can't contain a backtick, and an unclosed fence runs to the end
/// of the document. Unlike CommonMark, any indentation is accepted so fences
/// nested in list items are found.
List<MarkdownCodeBlock> extractMarkdownDartBlocks(
  String filePath,
  String content,
) {
  final lines = const LineSplitter().convert(content);
  final blocks = <MarkdownCodeBlock>[];

  // The opening fence of the block being read, if any.
  String? fenceMarker;
  // Whether the open fence is a `dart` fence, as opposed to a fence whose
  // content is skipped.
  var isDartFence = false;
  String? currentInfo;
  int? startLine;
  final buffer = <String>[];

  void addBlock(int endLine) {
    final code = buffer.join('\n');
    final firstLine = startLine!;
    blocks.add(
      MarkdownCodeBlock(
        filePath: filePath,
        startLine: firstLine,
        endLine: endLine < firstLine ? firstLine : endLine,
        infoString: currentInfo!,
        code: code,
        isExpectedErrorExample: _detectExpectedError(lines, firstLine, code),
        isAntiPatternExample: _detectAntiPattern(lines, firstLine, code),
      ),
    );
  }

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final marker = fenceMarker;
    if (marker == null) {
      final match = _openFence.firstMatch(line);
      if (match == null) continue;
      final opener = match.group(1)!;
      final info = match.group(2)!.trim();
      if (opener.startsWith('`') && info.contains('`')) continue;
      fenceMarker = opener;
      isDartFence =
          info == 'dart' ||
          info.startsWith('dart ') ||
          info.startsWith('dart#');
      if (isDartFence) {
        currentInfo = info;
        startLine = i + 2; // 1-based first line of code inside fence
        buffer.clear();
      }
    } else if (_closesFence(line, marker)) {
      if (isDartFence) addBlock(i); // i is the 1-based line before the fence.
      fenceMarker = null;
      isDartFence = false;
      currentInfo = null;
      startLine = null;
    } else if (isDartFence) {
      buffer.add(line);
    }
  }
  // An opener on the last line has no code lines, so it has no block.
  if (isDartFence && startLine! <= lines.length) addBlock(lines.length);
  return blocks;
}

final _openFence = RegExp(r'^\s*(`{3,}|~{3,})(.*)$');

/// Whether [line] closes a fence opened with [opener].
bool _closesFence(String line, String opener) {
  final trimmed = line.trim();
  return trimmed.length >= opener.length &&
      trimmed.split('').every((c) => c == opener[0]);
}

bool _detectExpectedError(
  List<String> mdLines,
  int blockStartLine,
  String code,
) {
  if (RegExp(
    r'//\s*(Error:|ERROR\b|Compile-time error)',
    caseSensitive: false,
  ).hasMatch(code)) {
    return true;
  }
  final startIdx = (blockStartLine - 5).clamp(0, blockStartLine - 1);
  for (var i = startIdx; i < blockStartLine - 1 && i < mdLines.length; i++) {
    if (RegExp(
      r'(Fails Static Analysis|INCORRECT|Bad Example|Compile-time error|will fail to compile)',
      caseSensitive: false,
    ).hasMatch(mdLines[i])) {
      return true;
    }
  }
  return false;
}

bool _detectAntiPattern(List<String> mdLines, int blockStartLine, String code) {
  if (RegExp(
    r"^\s*//\s*(Bad|Avoid|DON'T)\b",
    caseSensitive: false,
  ).hasMatch(code)) {
    return true;
  }
  final startIdx = (blockStartLine - 4).clamp(0, blockStartLine - 1);
  for (var i = startIdx; i < blockStartLine - 1 && i < mdLines.length; i++) {
    if (RegExp(
      r'(\*\*Avoid:\*\*|\bBad:|\*Bad\b|Hard to follow:)',
      caseSensitive: false,
    ).hasMatch(mdLines[i])) {
      return true;
    }
  }
  return false;
}
