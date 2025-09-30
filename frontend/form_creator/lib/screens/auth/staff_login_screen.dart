// lib/screens/auth/staff_login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:form_creator/providers/auth_provider.dart';
import 'package:form_creator/screens/staff/staff_dashboard_screen.dart'; // Will create this next

class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // Key for form validation

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() async {
    // Validate form fields
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Attempt to log in
      bool success = await authProvider.staffLogin(
        _usernameController.text.trim(),
        _passwordController.text.trim(),
      );

      // Check if the widget is still mounted before navigating or showing SnackBar
      if (mounted) {
        if (success) {
          // On successful login, navigate to the StaffDashboardScreen and replace the current screen
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const StaffDashboardScreen()),
          );
        } else {
          // On failure, show an error message using a SnackBar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(authProvider.errorMessage ?? 'Login failed. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use Consumer to listen for changes in AuthProvider's isLoading state
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Login'),
        centerTitle: true,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white, // Text color for app bar title
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey, // Associate GlobalKey with the Form
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo or Icon for the login screen
                const Icon(
                  Icons.person_pin_circle_rounded, // Changed icon for a more distinct look
                  size: 100,
                  color: Colors.blueGrey,
                ),
                const SizedBox(height: 40),

                // Username Input Field
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: 'Enter staff username',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    prefixIcon: Icon(Icons.person),
                    filled: true,
                    fillColor: Colors.white70,
                  ),
                  keyboardType: TextInputType.text,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Username cannot be empty';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Password Input Field
                TextFormField(
                  controller: _passwordController,
                  obscureText: true, // Hides input for password
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    hintText: 'Enter staff password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    prefixIcon: Icon(Icons.lock),
                    filled: true,
                    fillColor: Colors.white70,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password cannot be empty';
                    }
                    if (value.length < 6) { // Example: minimum password length
                      return 'Password must be at least 6 characters long';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),

                // Login Button
                Consumer<AuthProvider>( // Listen to AuthProvider's state
                  builder: (context, authProvider, child) {
                    return authProvider.isLoading
                        ? const CircularProgressIndicator() // Show loading spinner when loading
                        : ElevatedButton(
                            onPressed: _submitLogin, // Call login function
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 55), // Full width button
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: Theme.of(context).primaryColor, // Button background color
                              foregroundColor: Colors.white, // Button text color
                              elevation: 5, // Add a slight shadow
                            ),
                            child: const Text(
                              'Login',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}