# Flutter widgets

```dart
import 'package:flutter/material.dart';

class ConstrainedContent extends StatelessWidget {
  const ConstrainedContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800.0),
        child: Text('Hello'),
      ),
    );
  }
}
```

A widget doesn't hide a real error in plain Dart.

```dart
int count() => 'three';
```
