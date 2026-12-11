import 'package:easy_localization/easy_localization.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'core/mock_failure_switch.dart';
import 'core/read_flags_storage.dart';
import 'features/notices/data/datasources/notices_api_adapter.dart';
import 'features/notices/data/repositories/notices_repository_impl.dart';
import 'features/notices/domain/providers/notices_repository_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final failureSwitch = DebugFailureSwitch();
  final dio = Dio()
    ..httpClientAdapter = NoticesMockAdapter(
      storage: SharedPreferencesReadFlagsStorage(),
      failureSwitch: failureSwitch,
      checkConnectivity: Connectivity().checkConnectivity,
    );
  final noticesRepository = NoticesRepositoryImpl(dio);

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        overrides: [
          noticesRepositoryProvider.overrideWithValue(noticesRepository),
          debugFailureSwitchProvider.overrideWithValue(failureSwitch),
        ],
        child: const NoticeBoardApp(),
      ),
    ),
  );
}

class NoticeBoardApp extends StatelessWidget {
  const NoticeBoardApp({super.key});

  @override
  Widget build(BuildContext context) {
    final easyLocalizationDelegate = context.localizationDelegates.first;

    return MaterialApp.router(
      onGenerateTitle: (_) => tr('app.title'),
      routerConfig: appRouter,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: [
        // Keep easy_localization's delegate and use material_ui's Material delegate.
        easyLocalizationDelegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
