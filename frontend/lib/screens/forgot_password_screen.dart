import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_globals.dart';
import '../providers/auth_provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final _requestFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();

  final TextEditingController _requestEmailCtrl = TextEditingController();
  final TextEditingController _resetTokenCtrl = TextEditingController();
  final TextEditingController _newPasswordCtrl = TextEditingController();

  bool _submittingRequest = false;
  bool _submittingReset = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _requestEmailCtrl.dispose();
    _resetTokenCtrl.dispose();
    _newPasswordCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String message, {Color? backgroundColor}) {
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  Future<void> _sendResetRequest() async {
    if (!_requestFormKey.currentState!.validate()) return;

    setState(() => _submittingRequest = true);
    try {
      final message = await context.read<AuthProvider>().forgotPassword(_requestEmailCtrl.text.trim());
      _showMessage(message);
      if (mounted) {
        _tabController.animateTo(1);
      }
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      _showMessage(message, backgroundColor: Colors.red);
    } finally {
      if (mounted) {
        setState(() => _submittingRequest = false);
      }
    }
  }

  Future<void> _submitNewPassword() async {
    if (!_resetFormKey.currentState!.validate()) return;

    setState(() => _submittingReset = true);
    try {
      final message = await context.read<AuthProvider>().resetPassword(
            _resetTokenCtrl.text.trim(),
            _newPasswordCtrl.text,
          );
      _showMessage(message);
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      _showMessage(message, backgroundColor: Colors.red);
    } finally {
      if (mounted) {
        setState(() => _submittingReset = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Password Recovery'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Request Reset'),
            Tab(text: 'Set New Password'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _requestFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Enter your account email to receive a reset token/link.'),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: _requestEmailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(labelText: 'Email'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Email is required';
                      if (!value.contains('@')) return 'Enter a valid email';
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _submittingRequest ? null : _sendResetRequest,
                    child: _submittingRequest
                        ? SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text('Send Reset Request'),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _resetFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Paste the reset token and choose your new password.'),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: _resetTokenCtrl,
                    decoration: InputDecoration(labelText: 'Reset Token'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Reset token is required';
                      return null;
                    },
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: _newPasswordCtrl,
                    obscureText: true,
                    decoration: InputDecoration(labelText: 'New Password'),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'New password is required';
                      if (value.length < 6) return 'Password must be at least 6 characters';
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _submittingReset ? null : _submitNewPassword,
                    child: _submittingReset
                        ? SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text('Reset Password'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
