import 'package:flutter/material.dart';
import 'app.dart';
import 'state/vaulta_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = VaultaStore();
  await store.init();
  runApp(VaultaApp(store: store));
}
