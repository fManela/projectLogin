import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:url_launcher/url_launcher.dart' as launcher;

import 'package:http/http.dart' as http;
import 'dart:convert';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
      Future<void> sendRegisterToServer(String email, String password) async {
        try {
          final response = await http.post(
            Uri.parse('http://localhost:3000/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          );
          if (response.statusCode == 200) {
            setState(() {
              _isSuccess = true;
              _feedbackMessage = 'Registration successful! You can now log in.';
              
              _emailController.clear();
              _passwordController.clear();
            });
           
          } else {
            setState(() {
              _isSuccess = false;
              _feedbackMessage = 'Registration error: ${response.body}';
            });
          }
        } catch (e) {
          setState(() {
            _isSuccess = false;
            _feedbackMessage = "Error connecting to the server.";
          });
        }
      }
    final List<Color> _heartColors = [
      Color.fromARGB(255, 131, 10, 237),
      Color.fromARGB(255, 184, 62, 49),
      Color.fromARGB(255, 155, 237, 4),
      Color.fromARGB(255, 1, 242, 109),
    ];
    late AnimationController _colorController;
    late Animation<int> _colorAnimation;

    @override
    void initState() {
      super.initState();
      _colorController = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 2),
      )..repeat();
      _colorAnimation = IntTween(begin: 0, end: _heartColors.length - 1)
          .animate(CurvedAnimation(parent: _colorController, curve: Curves.linear));
    }

    @override
    void dispose() {
      _colorController.dispose();
      super.dispose();
    }
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isSubmitting = false;
  String? _feedbackMessage;
  bool _isSuccess = false;
  bool _isRegisterMode = false;

  Future<void> openGoogleAccountChooser() async {
    final url = Uri.parse('https://accounts.google.com/AccountChooser?service=mail');
    await launcher.launchUrl(url, mode: launcher.LaunchMode.externalApplication);
  }

  Future<void> sendLoginToServer(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        setState(() {
          _isSuccess = true;
          _feedbackMessage = 'You have successfully connected!';
        });
      } else {
        setState(() {
          _isSuccess = false;
          _feedbackMessage = 'Connection error: ${response.body}';
        });
      }
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _feedbackMessage = "Error connecting to the server.";
      });
    }
  }

  void _submit() async {
    setState(() {
      _isSubmitting = true;
      _feedbackMessage = null;
    });
    if (_formKey.currentState!.validate()) {
      await sendLoginToServer(_emailController.text, _passwordController.text);
      setState(() {
        _isSubmitting = false;
      });
    } else {
      setState(() {
        _isSuccess = false;
        _feedbackMessage = 'Please correct the marked fields.';
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E7FA),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Center(
            child: SingleChildScrollView(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 900),
                margin: const EdgeInsets.all(24),
                child: constraints.maxWidth < 600
                    ? Column(
                        children: [
                          _buildLeftPanel(),
                          _buildRightPanel(),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: _buildLeftPanel()),
                          Expanded(child: _buildRightPanel()),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLeftPanel() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF5563C1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          bottomLeft: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _colorController,
            builder: (context, child) {
              return Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Center(
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.favorite,
                      color: _heartColors[_colorAnimation.value],
                      size: 48,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: 220,
            height: 180,
            child: FittedBox(
              fit: BoxFit.contain,
              child: Icon(Icons.person_rounded, color: Colors.white, size: 120),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Welcome:) ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'Just a couple of clicks and we start 👍👍👍',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildRightPanel() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
      child: Center(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isRegisterMode ? 'Register' : 'Log in',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 119, 135, 240),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email is required';
                    }
                    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+');
                    if (!emailRegex.hasMatch(value)) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password is required';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          final TextEditingController _forgotPasswordController = TextEditingController();
                          return AlertDialog(
                            title: const Text('Enter your new password'),
                            content: TextField(
                              controller: _forgotPasswordController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'New Password',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  _passwordController.text = _forgotPasswordController.text;
                                  Navigator.of(context).pop();
                                },
                                child: const Text('Save'),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3A437A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            if (_isRegisterMode) {
                              setState(() {
                                _isSubmitting = true;
                                _feedbackMessage = null;
                              });
                              if (_formKey.currentState!.validate()) {
                                await sendRegisterToServer(_emailController.text, _passwordController.text);
                                setState(() {
                                  _isSubmitting = false;
                                  _isRegisterMode = false; // חזור למצב לוגין אחרי רישום
                                });
                              } else {
                                setState(() {
                                  _isSuccess = false;
                                  _feedbackMessage = 'Please correct the marked fields.';
                                  _isSubmitting = false;
                                });
                              }
                            } else {
                              _submit();
                            }
                          },
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isRegisterMode ? 'Register' : 'Log In', style: const TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: const [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text('Or'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: SvgPicture.asset(
                          'assets/google_logo.svg',
                          width: 14,
                          height: 14,
                        ),
                        label: const Text('Google'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 254, 254, 255),
                          foregroundColor: const Color.fromARGB(255, 4, 73, 222),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: openGoogleAccountChooser,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.facebook, color: Color.fromARGB(255, 40, 7, 251)),
                        label: const Text('Facebook'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 244, 244, 245),
                          foregroundColor: const Color.fromARGB(255, 14, 7, 231),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () async {
                          final url = Uri.parse(
                            'https://www.facebook.com/v12.0/dialog/oauth?'
                            'client_id=YOUR_FACEBOOK_APP_ID&'
                            'redirect_uri=http://localhost:3000/auth/facebook/callback&'
                            'response_type=code&'
                            'scope=email,public_profile'
                          );
                          await launcher.launchUrl(url, mode: launcher.LaunchMode.externalApplication);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_isRegisterMode ? 'Already have an account?' : 'Have no account yet?'),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isRegisterMode = !_isRegisterMode;
                          _feedbackMessage = null;
                          _emailController.clear();
                          _passwordController.clear();
                        });
                      },
                      child: Text(_isRegisterMode ? 'Log In' : 'Register'),
                    ),
                  ],
                ),
                if (_feedbackMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      _feedbackMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _isSuccess ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}  