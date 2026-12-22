import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'core/app_localizations.dart';
import 'services/localization_service.dart';
import 'services/permission_service.dart';
import 'services/storage_service.dart';
import 'services/task_service.dart';
import 'services/log_service.dart';
import 'services/project_service.dart';
import 'services/build_service.dart';
import 'screens/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Set system UI style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF101522),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(OfflineLabApp());
}

class OfflineLabApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocalizationService()..loadPreference()),
        ChangeNotifierProvider(create: (_) => PermissionService()),
        ChangeNotifierProvider(create: (_) => StorageService()),
        ChangeNotifierProvider(create: (_) => TaskService()..loadState()),
        ChangeNotifierProvider(create: (_) => LogService()),
        ChangeNotifierProvider(create: (_) => ProjectService()..loadState()),
        ChangeNotifierProvider(create: (ctx) => BuildService(
          ctx.read<ProjectService>(),
          ctx.read<StorageService>(),
        )),
      ],
      child: Consumer<LocalizationService>(
        builder: (context, localizationService, _) {
          return MaterialApp(
            title: 'OFFLINE LAB',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.dark,
            locale: localizationService.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: SplashScreen(),
          );
        },
      ),
    );
  }
}