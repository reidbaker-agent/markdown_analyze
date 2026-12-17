# Expected errors

**Input (Fails Static Analysis):**

```dart
void printInts(List<int> a) => print(a);

void main() {
  final list = <String>[];
  printInts(list);
}
```

**Output (Passes Static Analysis):**

```dart
void printInts(List<int> a) => print(a);

void main() {
  final list = <int>[];
  printInts(list);
}
```

A block can also mark its own error.

```dart
class Thermometer {
  String temperature; // Error: Non-nullable instance field must be initialized
}
```

**Input (Fails Static Analysis):**

```dart
class Animal {
  void chase(Animal a) {}
}

class Cat extends Animal {
  @override
  void chase(Mouse a) {}
}
```
