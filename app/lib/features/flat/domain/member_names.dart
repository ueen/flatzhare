/// Two flatmates can't share a name, so the app can always tell them apart.
/// Names compare like on the server: case and extra spaces don't count.
String nameKey(String name) =>
    name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

/// Whether [name] is already one of [names].
bool nameTaken(Iterable<String> names, String name) {
  final key = nameKey(name);
  return key.isNotEmpty && names.any((n) => nameKey(n) == key);
}
