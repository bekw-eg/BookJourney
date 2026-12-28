import 'package:flutter/services.dart';

const channel = MethodChannel('book_journey/reading');
Future<int?> load(String name) => channel.invokeMethod<int>('load', name);
Future<void> save(String name, int mask) =>
    channel.invokeMethod<void>('save', {'name': name, 'mask': mask});
