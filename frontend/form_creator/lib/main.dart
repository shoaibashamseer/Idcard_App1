// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:form_creator/providers/auth_provider.dart';
import 'package:form_creator/screens/auth/staff_login_screen.dart';
import 'package:form_creator/screens/staff/staff_dashboard_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: Builder( // This Builder provides a new BuildContext that has access to AuthProvider
        builder: (context) {
          return MaterialApp(
            title: 'Printing Shop App',
            theme: ThemeData(
              primarySwatch: Colors.blue,
              visualDensity: VisualDensity.adaptivePlatformDensity,
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            home: const LoginChecker(), // LoginChecker is defined below, only once.
          );
        }
      ),
    );
  }
}

// Define LoginChecker and its State ONLY ONCE
class LoginChecker extends StatefulWidget {
  const LoginChecker({super.key});

  @override
  State<LoginChecker> createState() => _LoginCheckerState();
}

class _LoginCheckerState extends State<LoginChecker> {
  @override
  void initState() {
    super.initState();
    // Schedule a callback for after the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Access the AuthProvider and check login status here
      // listen: false is crucial as we are outside the build method's Consumer
      Provider.of<AuthProvider>(context, listen: false).checkLoginStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        } else if (authProvider.isAuthenticated) {
          return const StaffDashboardScreen();
        } else {
          return const StaffLoginScreen();
        }
      },
    );
  }
}
