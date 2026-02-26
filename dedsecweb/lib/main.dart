import 'package:flutter/material.dart';
import 'app_settings.dart';
import 'ui/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appSettings = AppSettings();
  await appSettings.loadSettings();
  runApp(DedsecWebApp(settings: appSettings));
}

class DedsecWebApp extends StatelessWidget {
  final AppSettings settings;
  const DedsecWebApp({Key? key, required this.settings}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, child) {
        return MaterialApp(
          title: 'DedsecWeb',
          themeMode: settings.themeModeEnum,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.deepPurple,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          home: HomeScreen(settings: settings),
        );
      },
    );
  }
}
