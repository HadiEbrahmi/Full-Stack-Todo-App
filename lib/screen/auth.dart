import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/constants/colors.dart';
import 'dart:convert';

import 'package:todo_app/screen/home.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _usernameFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  bool _isLogin = true;
  bool _isLoading = false;
  String _enteredEmail = '';
  String _enteredPassword = '';
  String _enteredUsername = '';

  Future<void> _submit() async {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) return;

    setState(() => _isLoading = true);
    _formKey.currentState!.save();

    try {
      final url = Uri.parse(
          'http://10.0.2.2:3000/api/users/${_isLogin ? 'login' : 'signup'}');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(
          _isLogin
              ? {
                  'email': _enteredEmail,
                  'password': _enteredPassword,
                }
              : {
                  'username': _enteredUsername,
                  'email': _enteredEmail,
                  'password': _enteredPassword,
                },
        ),
      );

      final responseData = json.decode(response.body);
      if (response.statusCode >= 400) {
        throw HttpException(responseData['message'] ?? 'Authentication failed');
      }

      final token = responseData['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString('user_name', responseData['user']['username']);
      await prefs.setString('user_email', responseData['user']['email']);

      // Navigate to Home page on success
      Navigator.of(context).push(MaterialPageRoute(
        builder: (ctx) => Home(
          username: responseData['user']['username'],
        ),
      ));
      _clearFields();
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearFields() {
    setState(() {
      _emailController.clear();
      _passwordController.clear();
      if (!_isLogin) _usernameController.clear();
    });
  }

  void _toggleAuthMode() {
    _formKey.currentState?.reset(); // Clear form when switching
    setState(() {
      _isLogin = !_isLogin;
    });
    // Set focus to email field after switching
    FocusScope.of(context).requestFocus(_emailFocusNode);
  }

  @override
  void dispose() {
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _usernameFocusNode.dispose();
    // Clean up controllers
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty || !value.contains('@')) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.trim().length < 8) {
      return 'Password must be at least 8 characters long.';
    }
    return null;
  }

  String? _validateUsername(String? value) {
    if (value == null || value.isEmpty) return 'Username is required';
    if (value.length < 4) return 'Username must be at least 4 characters';
    if (value.contains(' ')) return 'Username cannot contain spaces';
    if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value)) {
      return 'Only letters and numbers are allowed';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSignInUpScaffoldColor,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: const EdgeInsets.all(30),
                child: Text(
                  _isLogin ? "Login to your account" : "Create an account",
                  style: const TextStyle(fontSize: 26, color: kPrimaryColor),
                ),
              ),
              Card(
                color: kSignInUpScaffoldColor,
                margin: const EdgeInsets.all(20),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!_isLogin)
                          TextFormField(
                            style: const TextStyle(color: Colors.white70),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: kTextFieldColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                    width: 2, color: Colors.black),
                              ),
                              hintText: "Hadi",
                              hintStyle: const TextStyle(color: Colors.white38),
                              labelStyle: const TextStyle(color: kPrimaryColor),
                              labelText: "Username",
                            ),
                            autocorrect: false,
                            validator: _validateUsername,
                            onSaved: (value) => _enteredUsername = value!,
                            controller: _usernameController,
                            onFieldSubmitted: (_) => FocusScope.of(context)
                                .requestFocus(_emailFocusNode),
                          ),
                        const SizedBox(
                          height: 10,
                        ),
                        TextFormField(
                          style: const TextStyle(color: Colors.white70),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: kTextFieldColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  width: 2, color: Colors.black),
                            ),
                            hintText: "someone@gmail.com",
                            hintStyle: const TextStyle(color: Colors.white38),
                            labelStyle: const TextStyle(color: kPrimaryColor),
                            labelText: "Email",
                          ),
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          textCapitalization: TextCapitalization.none,
                          validator: _validateEmail,
                          onSaved: (value) => _enteredEmail = value!,
                          controller: _emailController,
                          onFieldSubmitted: (_) => FocusScope.of(context)
                              .requestFocus(_passwordFocusNode),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        TextFormField(
                          style: const TextStyle(color: Colors.white70),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: kTextFieldColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  width: 2, color: Colors.black),
                            ),
                            hintText: "*********",
                            hintStyle: const TextStyle(color: Colors.white38),
                            labelStyle: const TextStyle(color: kPrimaryColor),
                            labelText: "Password",
                          ),
                          obscureText: true,
                          validator: _validatePassword,
                          onSaved: (value) => _enteredPassword = value!,
                          controller: _passwordController,
                          onFieldSubmitted: (_) => _isLogin
                              ? _submit()
                              : FocusScope.of(context)
                                  .requestFocus(_usernameFocusNode),
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: kButtonColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              )),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 15.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _isLoading
                                      ? 'Processing...'
                                      : _isLogin
                                          ? 'Login'
                                          : 'Signup',
                                  style: const TextStyle(
                                      color: Colors.black87, fontSize: 16),
                                ),
                                const SizedBox(width: 10),
                                const Icon(
                                  Icons.login,
                                  color: Colors.black87,
                                )
                              ],
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _isLoading ? null : _toggleAuthMode,
                          child: Text(
                            _isLogin
                                ? 'Create an account'
                                : 'I already have an account',
                            style: const TextStyle(color: kPrimaryColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
