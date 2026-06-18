import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_lite/core/router.dart';
import 'package:youtube_lite/providers/auth_provider.dart';
import 'package:youtube_lite/providers/video_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final authProvider = AuthProvider();
  await authProvider.tryAutoLogin();

  runApp(MyApp(authProvider: authProvider));
}

class MyApp extends StatelessWidget {
  final AuthProvider authProvider;
  const MyApp({super.key, required this.authProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => VideoProvider()),
      ],
      child: MaterialApp.router(
        title: 'YouTube Lite',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(useMaterial3: true),
        darkTheme: ThemeData.dark(useMaterial3: true),
        themeMode: ThemeMode.dark,
        routerConfig: router,
      ),
    );
  }
}
