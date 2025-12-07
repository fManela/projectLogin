import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart' as launcher;
import 'package:http/http.dart' as http;
import 'dart:convert';

class LoginPage2 extends StatefulWidget {
  const LoginPage2({Key? key}) : super(key: key);

  @override
  State<LoginPage2> createState() => _LoginPage2State();
}

class _LoginPage2State extends State<LoginPage2> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  String? feedbackMessage;
  bool isSuccess = false;

  void _submit() async {
    setState(() {
      feedbackMessage = null;
    });
    if (_formKey.currentState!.validate()) {
      await sendRegisterToServer(
        nameController.text,
        emailController.text,
        passwordController.text,
      );
      setState(() {
       
      });
    } else {
      setState(() {
        isSuccess = false;
        feedbackMessage = 'Please correct the marked fields.';
      });
    }
  }

  Future<void> sendRegisterToServer(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        setState(() {
          isSuccess = true;
          feedbackMessage = 'Registration successful!';
        });
      } else {
        setState(() {
          isSuccess = false;
          feedbackMessage = 'Registration error: ${response.body}';
        });
      }
    } catch (e) {
      setState(() {
        isSuccess = false;
        feedbackMessage = "Error connecting to the server.";
      });
    }
  }
    final List<Color> _heartColors = [
      Color.fromARGB(255, 237, 10, 10),
      Color.fromARGB(255, 49, 184, 182),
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
        
      }
    } catch (e) {
      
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
                const Text(
                  'Register',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 119, 135, 240),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
               
                TextFormField(
                  controller: emailController,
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
                  controller: passwordController,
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
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3A437A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _submit,
                    child: const Text('log in', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 16),
                if (feedbackMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      feedbackMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSuccess ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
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
              
                if (feedbackMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      feedbackMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSuccess ? Colors.green : Colors.red,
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
