import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/boss_home_screen.dart';
import 'screens/worker_home_screen.dart';
import 'screens/project_form_screen.dart';
import 'screens/project_tasks_screen.dart';
import 'screens/task_form_screen.dart';
import 'screens/task_detail_screen.dart';
import 'services/auth_service.dart';

void main() {
  runApp(const NVTasksApp());
}

class NVTasksApp extends StatelessWidget {
  const NVTasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NV Tasks',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/boss-home': (context) => const BossHomeScreen(),
        '/worker-home': (context) => const WorkerHomeScreen(),
        '/project-form': (context) => const ProjectFormScreen(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: AuthService.isLoggedIn(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.data == true) {
          return FutureBuilder<String?>(
            future: AuthService.getUserRole(),
            builder: (context, roleSnapshot) {
              if (roleSnapshot.data == 'Jefe') {
                return const BossHomeScreen();
              } else {
                return const WorkerHomeScreen();
              }
            },
          );
        }
        
        return const LoginScreen();
      },
    );
  }
}
