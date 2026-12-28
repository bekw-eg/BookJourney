import 'package:flutter/services.dart';

const channel = MethodChannel('book_journey/reading');
Future<int> load() async => await channel.invokeMethod<int>('load') ?? 0;
Future<void> save(int mask) => channel.invokeMethod<void>('save', mask);
