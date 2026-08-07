import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:maybach/core/config/app_router.dart';
import 'package:maybach/core/di/injection_container.dart' as di;
import 'package:maybach/core/theme/app_theme.dart';
import 'package:maybach/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:maybach/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:maybach/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:maybach/features/settings/presentation/bloc/settings_event.dart';
import 'package:maybach/features/settings/presentation/bloc/settings_state.dart';

import 'package:maybach/firebase_options.dart';
import 'package:maybach/core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase init failed or already initialized: $e');
  }

  await NotificationService().init();

  await Hive.initFlutter();
  await di.init();

  runApp(const NearbyMatchApp());
}

class NearbyMatchApp extends StatelessWidget {
  const NearbyMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<ProfileBloc>()),
        BlocProvider(create: (_) => di.sl<SettingsBloc>()..add(LoadSettings())),
        BlocProvider(create: (_) => di.sl<NearbyBloc>()),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return MaterialApp(
            title: 'Maybach',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light, // Default to light as requested
            initialRoute: '/',
            onGenerateRoute: AppRouter.generateRoute,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
