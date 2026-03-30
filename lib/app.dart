import 'package:control_parental/core/config/init_page.dart';
import 'package:control_parental/features/dashboard/domain/provider/activity_report_provider.dart';
import 'package:control_parental/features/filters/ui/pages/filters_page.dart';
import 'package:control_parental/features/notifications/domain/provider/notification_provider.dart';
import 'package:control_parental/features/notifications/ui/pages/notification_page.dart';
import 'package:control_parental/features/time/ui/pages/app_page.dart';
import 'package:control_parental/features/time/ui/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:control_parental/core/theme/app_theme.dart';
import 'package:control_parental/core/theme/theme_provider.dart';
import 'package:control_parental/features/auth/domain/provider/auth_provider.dart';
import 'package:control_parental/features/profile/domain/provider/child_provider.dart';

import 'package:control_parental/features/auth/ui/page/login_page.dart';
import 'package:control_parental/features/auth/ui/page/register_page.dart';
import 'package:control_parental/features/auth/ui/page/profile_page.dart';
import 'package:control_parental/features/profile/ui/page/profile_son_firt_page.dart';
import 'package:control_parental/features/profile/ui/page/profile_son_page.dart';
import 'package:control_parental/features/profile/ui/page/link_device_page.dart';
import 'package:control_parental/core/layout/main_layout.dart';
import 'package:control_parental/features/dashboard/ui/pages/dashbord.dart';
import 'package:control_parental/features/time/ui/pages/limit_time_page.dart';
import 'package:control_parental/features/configuration/ui/pages/configuration_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) {
            final auth = AuthProvider();
            auth.loadUser();
            return auth;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final provider = ChildProvider();
            provider.loadChildren();
            return provider;
          },
        ),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ActivityReportProvider()),
      ],
      child: const AppView(),
    );
  }
}

class AppView extends StatelessWidget {
  const AppView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final authProvider = context.watch<AuthProvider>();
    final childProvider = context.watch<ChildProvider>();
    final activityProvider = context.watch<ActivityReportProvider>();
    final lightTheme = AppTheme.lightTheme();
    final darkTheme = AppTheme.darkTheme();

    return MaterialApp(
      title: 'Control Parental',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeProvider.themeMode,
      initialRoute: '/',
      routes: {
        '/': (context) => const InitPage(),
        '/login': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/user-profile': (context) => const ProfilePage(),
        '/setup-first-child': (context) => const FirstChildSetupPage(),
        '/son-profile': (context) => const ProfileSonPage(),
        '/setting-limit': (context) => const ScreenLimitSettingsPage(),
        '/apps': (context) => const AppsPage(),
        '/link-device': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as String;
          return LinkDevicePage(linkCode: args);
        },
        '/notifications': (context) => const NotificationPage(),
        '/home': (context) => const MainLayout(child: ActivityReportView()),
        '/time': (context) => const MainLayout(child: ScreenTimePage()),

        '/configuration': (context) =>
            const MainLayout(child: ConfigurationPage()),
        '/filter': (context) => const MainLayout(child: ContentFilterScreen()),
      },

      onGenerateRoute: (settings) {
        final loggedIn = authProvider.isLoggedIn;

        if (!loggedIn &&
            settings.name != '/login' &&
            settings.name != '/register') {
          return MaterialPageRoute(builder: (_) => LoginPage());
        }

        if (loggedIn && settings.name == '/login') {
          final target = childProvider.hasChildren
              ? '/son-profile'
              : '/setup-first-child';
          return MaterialPageRoute(
            builder: (_) =>
                Navigator.of(context).pushReplacementNamed(target) as Widget,
          );
        }

        return null;
      },
    );
  }
}
