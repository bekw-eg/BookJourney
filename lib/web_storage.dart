import 'dart:html' as html;

Future<int> load() async =>
    int.tryParse(html.window.localStorage['bookJourney'] ?? '') ?? 0;
Future<void> save(int mask) async {
  html.window.localStorage['bookJourney'] = mask.toString();
}
