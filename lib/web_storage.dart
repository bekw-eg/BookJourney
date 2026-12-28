import 'dart:html' as html;

String key(String name) => name.isEmpty ? 'bookJourney' : 'bookJourney:$name';
Future<int?> load(String name) async =>
    int.tryParse(html.window.localStorage[key(name)] ?? '');
Future<void> save(String name, int mask) async {
  html.window.localStorage[key(name)] = mask.toString();
}
