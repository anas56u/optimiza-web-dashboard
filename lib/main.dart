import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/main_dashboard_layout.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/tasks/presentation/providers/task_provider.dart';
import 'features/training_plans/presentation/providers/training_plan_provider.dart';
import 'features/users/presentation/providers/user_provider.dart';
import 'features/notifications/presentation/providers/notification_provider.dart';
import 'features/messages/presentation/providers/message_provider.dart';
import 'injection_container.dart' as di;
import 'core/services/local_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocalNotificationService.init();
  await di.init();

  final prefs = di.sl<SharedPreferences>();
  final String? token = prefs.getString('token');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.sl<AuthProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<TaskProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<TrainingPlanProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<UserProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<NotificationProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<MessageProvider>()),
      ],
      child: OptimizaDashboardApp(initialToken: token),
    ),
  );
}

class OptimizaDashboardApp extends StatelessWidget {
  final String? initialToken;

  const OptimizaDashboardApp({super.key, this.initialToken});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.lightTheme;

    return MaterialApp(
      title: 'Optimiza Dashboard',
      debugShowCheckedModeBanner: false,
      theme: theme,
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      home: initialToken != null
          ? const MainDashboardLayout()
          : const LoginPage(),
          
    );
  }
}
