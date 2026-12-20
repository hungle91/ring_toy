import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await lockPortrait();
  runApp(const RingToyApp());
}

Future<void> lockPortrait() =>
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

class RingToyApp extends StatelessWidget {
  const RingToyApp({super.key});

  // The game screen replaces this empty scaffold in the first milestone-1 slice.
  @override
  Widget build(BuildContext context) =>
      const MaterialApp(title: 'Ring Toy', home: Scaffold());
}
