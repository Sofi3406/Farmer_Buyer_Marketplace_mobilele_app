import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../app_globals.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  String name = '', email = '', password = '', role = 'buyer', farmName = '', bio = '';
  Map<String, dynamic> location = {'coordinates': [0, 0], 'address': ''};

  void _showMessage(String message, {Color? backgroundColor}) {
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(decoration: InputDecoration(labelText: 'Name'), onSaved: (v) => name = v!),
              TextFormField(
                decoration: InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email is required';
                  if (!v.contains('@')) return 'Enter a valid email';
                  return null;
                },
                onSaved: (v) => email = v!.trim(),
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Password is required';
                  if (v.length < 6) return 'Password must be at least 6 characters';
                  return null;
                },
                onSaved: (v) => password = v!,
              ),
              DropdownButtonFormField<String>(
                initialValue: role,
                items: ['buyer', 'farmer'].map((r) => DropdownMenuItem(value: r, child: Text(r.toUpperCase()))).toList(),
                onChanged: (v) => setState(() => role = v!),
                decoration: InputDecoration(labelText: 'Role'),
              ),
              if (role == 'farmer') ...[
                TextFormField(
                  decoration: InputDecoration(labelText: 'Farm Name'),
                  validator: (v) {
                    if (role == 'farmer' && (v == null || v.trim().isEmpty)) {
                      return 'Farm name is required for farmers';
                    }
                    return null;
                  },
                  onSaved: (v) => farmName = v!.trim(),
                ),
                TextFormField(decoration: InputDecoration(labelText: 'Bio'), onSaved: (v) => bio = v!),
              ],
              TextFormField(
                decoration: InputDecoration(labelText: 'Address'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Address is required' : null,
                onSaved: (v) => location['address'] = v!.trim(),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSubmitting
                    ? null
                    : () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    final farmDetails = role == 'farmer' ? {'farmName': farmName, 'bio': bio} : null;
                    try {
                      setState(() => _isSubmitting = true);
                      await auth.register(name, email, password, role, location, farmDetails: farmDetails);
                      _showMessage('Registration successful. You are now logged in.');
                      Navigator.pop(context);
                    } catch (e) {
                      if (!mounted) return;
                      final message = e.toString().replaceFirst('Exception: ', '');
                      _showMessage(message, backgroundColor: Colors.red);
                    } finally {
                      if (mounted) setState(() => _isSubmitting = false);
                    }
                  }
                },
                child: _isSubmitting
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text('Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}