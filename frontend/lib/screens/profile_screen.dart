import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_globals.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback? onBack;

  ProfileScreen({this.onBack});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: onBack ?? () => Navigator.maybePop(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Logged in as ${auth.userRole}'),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await auth.logout();
                rootScaffoldMessengerKey.currentState?.showSnackBar(
                  SnackBar(content: Text('Logged out successfully.')),
                );
              },
              child: Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}