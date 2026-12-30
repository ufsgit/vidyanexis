import 'dart:io';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidyanexis/core/bloc/app_bloc_observer.dart';
import 'package:vidyanexis/core/di/app_blocs.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/firebase_options.dart';
import 'package:vidyanexis/routes/routes.dart';
import 'package:vidyanexis/utils/firebase_notification_service.dart';

final GlobalKey<ScaffoldMessengerState> navigatorKey =
    GlobalKey<ScaffoldMessengerState>();
bool isCompanyCode = true; // dont change... code - fathima123 , code - nayan123

Future<void> main() async {
  final bootStart = DateTime.now().millisecondsSinceEpoch;
  print('[PERF-BOOT] main() started');
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = const AppBlocObserver();
  GoogleFonts.config.allowRuntimeFetching = false;
  print('[PERF-BOOT] Flutter engine initialized');

  print('[PERF-BOOT] initialization started');
  final initStart = DateTime.now().millisecondsSinceEpoch;
  // Initialize dynamic base URL and cache token from storage
  final prefs = await SharedPreferences.getInstance();
  if (isCompanyCode) {
    HttpUrls.updateBaseUrl('');
    final storedUrl = prefs.getString('company_base_url') ?? '';
    if (storedUrl.isNotEmpty) {
      HttpUrls.updateBaseUrl(storedUrl);
    }
  }
  final token = prefs.getString('token') ?? '';
  if (token.isNotEmpty) {
    HttpRequest.updateCachedToken(token);
  }
  print(
      '[PERF-BOOT] initialization completed: ${DateTime.now().millisecondsSinceEpoch - initStart} ms');

  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    final notificationService = FirebaseNotificationService();
    await notificationService.initialize();

    print('[PERF-BOOT] runApp()');
    runApp(const MyApp());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await notificationService.handleInitialMessage();
    });
  } else {
    print('[PERF-BOOT] runApp()');
    runApp(const MyApp());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    print('[PERF-BOOT] root widget created');
    return MultiBlocProvider(
      providers: AppBlocs.providers,
      child: MaterialApp.router(
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.stylus,
            PointerDeviceKind.trackpad,
          },
        ),
        scaffoldMessengerKey: navigatorKey,
        color: const Color.fromARGB(255, 0, 90, 69),
        onGenerateTitle: (context) {
          final settingsProvider = context.read<SettingsProvider>();
          return '${settingsProvider.displayTitle} Admin';
        },
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color.fromARGB(255, 0, 90, 69),
          ),
          useMaterial3: true,
          fontFamily: GoogleFonts.inter().fontFamily,
          textTheme: GoogleFonts.interTextTheme(),
        ),
        routerConfig: appRouter,
      ),
    );
  }
}
