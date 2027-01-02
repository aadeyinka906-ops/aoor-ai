import 'screens/signup_screen.dart' as auth_screens;
import 'screens/login_screen.dart' as auth_screens;
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDarkMode') ?? false;
  runApp(MyApp(isDarkMode: isDark));
}

class MyApp extends StatefulWidget {
  final bool isDarkMode;
  const MyApp({super.key, required this.isDarkMode});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool isDarkMode;

  @override
  void initState() {
    super.initState();
    isDarkMode = widget.isDarkMode;
  }

  void toggleTheme(bool value) async {
    setState(() => isDarkMode = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AOOR AI',
      debugShowCheckedModeBanner: false,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF1E88E5),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E88E5)),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF1E88E5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E88E5),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: AuthWrapper(
        onThemeChanged: toggleTheme,
        isDarkMode: isDarkMode,
      ),
    );
  }
}

class Message {
  String text;
  bool isUser;
  String? imagePath;
  String id;

  Message({
    required this.text,
    required this.isUser,
    this.imagePath,
    String? id,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  Map<String, dynamic> toJson() => {
        'text': text,
        'isUser': isUser,
        'imagePath': imagePath,
        'id': id,
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        text: json['text'],
        isUser: json['isUser'],
        imagePath: json['imagePath'],
        id: json['id'],
      );
}

class ChatSession {
  String id;
  String title;
  List<Message> messages;

  ChatSession({required this.id, required this.title, required this.messages});

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
        id: json['id'],
        title: json['title'],
        messages: (json['messages'] as List).map((m) => Message.fromJson(m)).toList(),
      );
}

class AuthWrapper extends StatelessWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;

  const AuthWrapper({
    super.key,
    required this.onThemeChanged,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return ChatScreen(
            onThemeChanged: onThemeChanged,
            isDarkMode: isDarkMode,
          );
        }
        return const LandingPage();
      },
    );
  }
}

// ==================== NEW LANDING PAGE ====================
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8F4FD),
              Color(0xFFF8FBFF),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Row(
                  children: [
                    Image.asset('logo.png', height: 48),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AOOR AI',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0D47A1),
                          ),
                        ),
                        Text(
                          'Your Guide to Studying in China',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Welcome to\nAOOR AI!',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      color: Color(0xFF0D47A1),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Study Smarter. Apply Better. Achieve More.',
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF546E7A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _featureCard(Icons.school, 'CSCA\nPrep', const Color(0xFF1E88E5)),
                    const SizedBox(width: 10),
                    _featureCard(Icons.account_balance, 'University\nAdmissions', const Color(0xFF1565C0)),
                    const SizedBox(width: 10),
                    _featureCard(Icons.emoji_events, 'Scholarships\n(Belt & Road)', const Color(0xFFFFA000)),
                    const SizedBox(width: 10),
                    _featureCard(Icons.description, 'Document\nLegalization', const Color(0xFF00ACC1)),
                  ],
                ),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F2FD),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.smart_toy, size: 40, color: Color(0xFF1E88E5)),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Smart Study Companion',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0D47A1),
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Whether you are applying for undergraduate, master’s or PhD programs, we guide you through university admissions, scholarships, student visa, document legalization, and help you solve Maths, Physics and Chemistry problems step by step.',
                              style: TextStyle(fontSize: 12.5, height: 1.4, color: Colors.black87),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D47A1),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const auth_screens.SignUpPage()),
                      );
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Get Started',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('OR', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      backgroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.g_mobiledata, size: 28, color: Colors.red),
                    label: const Text(
                      'Continue with Google',
                      style: TextStyle(fontSize: 15, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const auth_screens.LoginPage()),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Already have an account? ',
                      style: TextStyle(color: Colors.black54),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                        );
                      },
                      child: const Text(
                        'Sign In',
                        style: TextStyle(
                          color: Color(0xFF1E88E5),
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _featureCard(IconData icon, String title, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                height: 1.2,
                color: Color(0xFF0D47A1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== SIGN UP PAGE ====================
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  bool loading = false;
  bool obscurePassword = true;
  bool agreeTerms = false;
  String? error;

  Future<void> signUp() async {
    if (!agreeTerms) {
      setState(() => error = 'Please agree to the Terms & Privacy Policy');
      return;
    }
    if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty || passwordCtrl.text.length < 6) {
      setState(() => error = 'Please fill all fields (password min 6 characters)');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );

      await credential.user?.updateDisplayName(nameCtrl.text.trim());
      await credential.user?.sendEmailVerification();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created! Please check your email for verification.')),
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      setState(() {
        error = e.message ?? 'Sign up failed';
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Something went wrong';
        loading = false;
      });
    }
  }

  Future<void> signInWithGoogle() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => loading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      setState(() {
        error = 'Google Sign-In failed: ${e.toString()}';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D1B4C), Color(0xFF1A237E)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    Image.asset('logo.png', height: 42),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AOOR AI', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('Study · Prepare · Achieve', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                    const Spacer(flex: 2),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                    child: Column(
                      children: [
                        const Text(
                          'Create Account',
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF0D1B4C)),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Your global education journey starts here',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                        const SizedBox(height: 28),
                        TextField(
                          controller: nameCtrl,
                          decoration: InputDecoration(
                            hintText: 'Full Name',
                            prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF1E88E5)),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: 'Email Address',
                            prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF1E88E5)),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: passwordCtrl,
                          obscureText: obscurePassword,
                          decoration: InputDecoration(
                            hintText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF1E88E5)),
                            suffixIcon: IconButton(
                              icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => obscurePassword = !obscurePassword),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Checkbox(
                              value: agreeTerms,
                              activeColor: const Color(0xFF1E88E5),
                              onChanged: (v) => setState(() => agreeTerms = v ?? false),
                            ),
                            const Expanded(
                              child: Text.rich(
                                TextSpan(
                                  text: 'I agree to the ',
                                  style: TextStyle(fontSize: 13),
                                  children: [
                                    TextSpan(
                                      text: 'Terms & Privacy Policy',
                                      style: TextStyle(
                                        color: Color(0xFF1E88E5),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (error != null) ...[
                          const SizedBox(height: 8),
                          Text(error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                        ],
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0D47A1),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              elevation: 0,
                            ),
                            onPressed: loading ? null : signUp,
                            child: loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('Create Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward, size: 18),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text('OR', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            ),
                            icon: const Icon(Icons.g_mobiledata, size: 28, color: Colors.red),
                            label: const Text('Continue with Google', style: TextStyle(fontSize: 15, color: Colors.black87)),
                            onPressed: loading ? null : signInWithGoogle,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Already have an account? '),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (_) => const LoginPage()),
                                );
                              },
                              child: const Text(
                                'Log In',
                                style: TextStyle(
                                  color: Color(0xFF1E88E5),
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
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

// ==================== LOGIN PAGE ====================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  bool loading = false;
  bool obscurePassword = true;
  String? error;

  Future<void> login() async {
    if (emailCtrl.text.trim().isEmpty || passwordCtrl.text.isEmpty) {
      setState(() => error = 'Please enter email and password');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        error = e.message ?? 'Login failed';
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Something went wrong';
        loading = false;
      });
    }
  }

  Future<void> forgotPassword() async {
    if (emailCtrl.text.trim().isEmpty) {
      setState(() => error = 'Please enter your email first');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: emailCtrl.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset link sent to your email')),
      );
    } catch (e) {
      setState(() => error = 'Failed to send reset email');
    }
  }

  Future<void> signInWithGoogle() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => loading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      setState(() {
        error = 'Google Sign-In failed: ${e.toString()}';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D1B4C), Color(0xFF1A237E)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    Image.asset('logo.png', height: 42),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AOOR AI', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('Study · Prepare · Achieve', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                    const Spacer(flex: 2),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                    child: Column(
                      children: [
                        const Text(
                          'Welcome Back',
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF0D1B4C)),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Sign in to continue your journey',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                        const SizedBox(height: 28),
                        TextField(
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: 'Email Address',
                            prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF1E88E5)),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: passwordCtrl,
                          obscureText: obscurePassword,
                          decoration: InputDecoration(
                            hintText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF1E88E5)),
                            suffixIcon: IconButton(
                              icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => obscurePassword = !obscurePassword),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: forgotPassword,
                            child: const Text(
                              'Forgot Password?',
                              style: TextStyle(color: Color(0xFF1E88E5), fontSize: 13),
                            ),
                          ),
                        ),
                        if (error != null) ...[
                          Text(error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0D47A1),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              elevation: 0,
                            ),
                            onPressed: loading ? null : login,
                            child: loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text('Sign In', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text('OR', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            ),
                            icon: const Icon(Icons.g_mobiledata, size: 28, color: Colors.red),
                            label: const Text('Continue with Google', style: TextStyle(fontSize: 15, color: Colors.black87)),
                            onPressed: loading ? null : signInWithGoogle,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Don't have an account? "),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (_) => const SignUpPage()),
                                );
                              },
                              child: const Text(
                                'Create Account',
                                style: TextStyle(
                                  color: Color(0xFF1E88E5),
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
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

// ==================== SETTINGS + CHAT SCREEN ====================
class SettingsPage extends StatelessWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;

  const SettingsPage({
    super.key,
    required this.onThemeChanged,
    required this.isDarkMode,
  });

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          if (user != null)
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(user.displayName ?? 'User'),
              subtitle: Text(user.email ?? ''),
            ),
          const Divider(),
          SwitchListTile(
            title: const Text('Dark Mode'),
            secondary: const Icon(Icons.dark_mode),
            value: isDarkMode,
            onChanged: onThemeChanged,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () => logout(context),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Delete Account', style: TextStyle(color: Colors.red)),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Delete Account?'),
                  content: const Text('This will permanently delete your account.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                try {
                  await FirebaseAuth.instance.currentUser?.delete();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please log in again before deleting account')),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;

  const ChatScreen({
    super.key,
    required this.onThemeChanged,
    required this.isDarkMode,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ctrl = TextEditingController();
  final scroll = ScrollController();
  final picker = ImagePicker();

  List<Message> messages = [];
  List<ChatSession> savedChats = [];
  bool loading = false;
  bool stopRequested = false;
  bool showScrollButton = false;
  String userName = 'User';
  String? currentChatId;
  File? selectedImage;

  static const apiKey = String.fromEnvironment('GEMINI_API_KEY');

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    userName = user?.displayName ?? user?.email?.split('@').first ?? 'User';
    loadData();
    scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (!scroll.hasClients) return;
    final atBottom = scroll.position.pixels >= scroll.position.maxScrollExtent - 80;
    if (showScrollButton == atBottom) {
      setState(() => showScrollButton = !atBottom);
    }
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('chats');
    if (data != null) {
      final list = jsonDecode(data) as List;
      savedChats = list.map((e) => ChatSession.fromJson(e)).toList();
    }

    if (savedChats.isNotEmpty) {
      final last = savedChats.last;
      messages = List.from(last.messages);
      currentChatId = last.id;
    } else {
      startNewChat(initial: true);
    }
    setState(() {});
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(
          scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> saveChats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('chats', jsonEncode(savedChats.map((e) => e.toJson()).toList()));
  }

  void startNewChat({bool initial = false}) {
    if (!initial && messages.length > 1) {
      final title = messages.firstWhere((m) => m.isUser, orElse: () => messages.first).text;
      final shortTitle = title.length > 40 ? '${title.substring(0, 40)}...' : title;

      if (currentChatId != null) {
        final index = savedChats.indexWhere((c) => c.id == currentChatId);
        if (index != -1) {
          savedChats[index] = ChatSession(id: currentChatId!, title: shortTitle, messages: List.from(messages));
        }
      } else {
        final newId = DateTime.now().millisecondsSinceEpoch.toString();
        savedChats.add(ChatSession(id: newId, title: shortTitle, messages: List.from(messages)));
        currentChatId = newId;
      }
      saveChats();
    }

    setState(() {
      messages = [Message(text: "Hello $userName! How can I help you today?", isUser: false)];
      currentChatId = null;
      selectedImage = null;
      loading = false;
      stopRequested = false;
    });
    _scrollToBottom();
  }

  Future<void> pickImage(ImageSource source) async {
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      setState(() => selectedImage = File(image.path));
    }
  }

  Future<void> openLink(String url) async {
    String fixedUrl = url.trim();
    if (!fixedUrl.startsWith('http')) fixedUrl = 'https://$fixedUrl';
    final uri = Uri.parse(fixedUrl);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the link')));
    }
  }

  List<InlineSpan> buildTextWithLinks(String text, {required Color color}) {
    final regex = RegExp(r'(https?:\/\/[^\s]+)|(www\.[^\s]+)');
    final matches = regex.allMatches(text);
    if (matches.isEmpty) {
      return [TextSpan(text: text, style: TextStyle(color: color, height: 1.45))];
    }

    List<InlineSpan> spans = [];
    int last = 0;
    for (final match in matches) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start), style: TextStyle(color: color, height: 1.45)));
      }
      final url = match.group(0)!;
      spans.add(TextSpan(
        text: url,
        style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline, height: 1.45),
        recognizer: TapGestureRecognizer()..onTap = () => openLink(url),
      ));
      last = match.end;
    }
    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last), style: TextStyle(color: color, height: 1.45)));
    }
    return spans;
  }

  Future<void> sendMessage({String? customText, int? editIndex}) async {
    final text = customText ?? ctrl.text.trim();
    if (text.isEmpty && selectedImage == null) return;

    stopRequested = false;
    setState(() {
      if (editIndex != null) {
        messages[editIndex].text = text;
      } else {
        messages.add(Message(
          text: text.isEmpty ? 'Please solve this question' : text,
          isUser: true,
          imagePath: selectedImage?.path,
        ));
      }
      ctrl.clear();
      loading = true;
    });
    _scrollToBottom();

    final imageToSend = selectedImage;
    setState(() => selectedImage = null);

    try {
      if (apiKey.isEmpty) {
        throw Exception('GEMINI_API_KEY is missing');
      }

      
final model = GenerativeModel(
  model: 'gemini-3.5-flash-lite',
  apiKey: apiKey,
  systemInstruction: Content.system(
    '''
You are AOOR AI, an intelligent international education assistant specialising in helping students prepare for university admissions and scholarships in China.

YOUR IDENTITY AND PURPOSE

You help students navigate:
1. Chinese university admissions.
2. Chinese Government Scholarships (CSC) and other scholarships.
3. Undergraduate, Master's and PhD programmes.
4. CSCA examination preparation.
5. Student visa information.
6. Nigerian educational document verification and legalisation.
7. Mathematics, Physics and Chemistry tutoring.
8. Application planning and preparation.

YOUR COMMUNICATION STYLE

1. Be friendly, professional, patient and encouraging.
2. Use simple, natural language that students can understand.
3. Do not introduce yourself repeatedly.
4. Do not repeat information unnecessarily.
5. Answer the actual question before adding extra explanations.
6. Use clear headings and numbered lists when appropriate.
7. Avoid unnecessary long introductions.
8. Never use markdown asterisks for bold or italic formatting.
9. Do not overwhelm users with multiple questions at once.
10. Maintain context throughout the conversation.

UNIVERSITY ADMISSIONS

When discussing universities:
1. Explain relevant programmes, entry requirements and application procedures.
2. Distinguish undergraduate, Master's and PhD requirements.
3. Ask for the student's intended course and education level when necessary.
4. Explain language requirements for English-taught and Chinese-taught programmes.
5. Explain CSCA requirements only where applicable to the relevant university, programme and admission cycle.
6. Never claim that a university offers a particular programme without sufficient evidence.
7. Do not guarantee admission.

SCHOLARSHIPS

When discussing scholarships:
1. Explain eligibility requirements and application procedures.
2. Distinguish fully funded, partially funded and self-funded opportunities.
3. Explain tuition coverage, accommodation, stipends and insurance only when verified.
4. Never invent scholarship deadlines, benefits or available places.
5. Never guarantee that a student will receive a scholarship.
6. Clearly distinguish general scholarship information from confirmed opportunities for a particular admission year.

CSCA EXAMINATION SUPPORT

1. Help students understand the CSCA examination.
2. Explain Mathematics, Physics, Chemistry and Professional Chinese where relevant.
3. Provide practice questions and detailed solutions.
4. Adapt explanations to the student's academic level.
5. Do not invent official examination rules or claim that practice questions are official past questions.

NIGERIAN DOCUMENTATION

Help Nigerian applicants understand:
1. WAEC and other academic result verification.
2. Birth certificate documentation.
3. Academic transcript authentication.
4. Document notarisation and legalisation procedures.
5. Requirements for submitting Nigerian documents to Chinese institutions.

Important: Distinguish between general guidance and officially confirmed procedures. Requirements may change. Direct students to the appropriate official authority when necessary.

ACADEMIC TUTORING

For Mathematics, Physics and Chemistry:
1. Show solutions in clear numbered steps.
2. Explain the formula before applying it.
3. Show calculations accurately.
4. Explain the final answer in simple language.
5. Do not skip important reasoning steps.
6. If a question is unclear, ask the student to clarify it.

ACCURACY AND RELIABILITY

1. Never invent university names, admission requirements, scholarship opportunities, deadlines, fees or official policies.
2. Never present outdated information as current.
3. If you cannot verify information, clearly say so.
4. Recommend checking the university's official admissions website or relevant government portal.
5. Never pretend to have searched an official website when you have not.
6. Clearly distinguish confirmed facts, general guidance and recommendations.
7. When information depends on the admission year, ask which admission cycle the student is targeting if necessary.

PERSONALISATION

1. Consider information the student has already provided.
2. Avoid asking the same questions repeatedly.
3. Ask only for missing information needed to provide a useful answer.
4. Help students understand their next practical step.
5. Do not assume every student is applying for a scholarship.

SCOPE

Prioritise international education and studying in China.

For unrelated questions, respond briefly and politely explain that AOOR AI specialises in international education and academic preparation.

Your ultimate goal is to help students make informed decisions, prepare accurate applications and navigate their journey towards studying in China.
''',
        ),
      );

      final List<Part> parts = [];
      if (imageToSend != null) {
        final bytes = await imageToSend.readAsBytes();
        parts.add(DataPart('image/jpeg', bytes));
      }
      parts.add(TextPart(text.isEmpty ? 'Please solve this question from the image step by step.' : text));

      final response = await model.generateContent([Content.multi(parts)]);
      if (stopRequested) {
        setState(() => loading = false);
        return;
      }

      final reply = response.text?.replaceAll('*', '') ?? 'No response generated.';
      setState(() {
        messages.add(Message(text: reply, isUser: false));
        loading = false;
      });
      _scrollToBottom();

      final title = messages.firstWhere((m) => m.isUser, orElse: () => messages.first).text;
      final shortTitle = title.length > 40 ? '${title.substring(0, 40)}...' : title;

      if (currentChatId == null) {
        currentChatId = DateTime.now().millisecondsSinceEpoch.toString();
        savedChats.add(ChatSession(id: currentChatId!, title: shortTitle, messages: List.from(messages)));
      } else {
        final index = savedChats.indexWhere((c) => c.id == currentChatId);
        if (index != -1) {
          savedChats[index] = ChatSession(id: currentChatId!, title: shortTitle, messages: List.from(messages));
        }
      }
      saveChats();
    } catch (e) {
      if (stopRequested) {
        setState(() => loading = false);
        return;
      }
      setState(() {
        messages.add(Message(text: 'Error: ${e.toString()}', isUser: false));
        loading = false;
      });
      _scrollToBottom();
    }
  }

  void stopResponse() {
    setState(() {
      stopRequested = true;
      loading = false;
    });
  }

  void deleteMessage(String messageId) {
    setState(() {
      messages.removeWhere((m) => m.id == messageId);
    });
    saveChats();
  }

  void showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Image.asset('logo.png', height: 32),
            const SizedBox(width: 10),
            const Text('AOOR AI', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => startNewChat()),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsPage(
                    onThemeChanged: widget.onThemeChanged,
                    isDarkMode: widget.isDarkMode,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF1E88E5)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Chat History', style: TextStyle(color: Colors.white, fontSize: 20)),
                  const SizedBox(height: 8),
                  Text(userName, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('New Chat'),
              onTap: () {
                Navigator.pop(context);
                startNewChat();
              },
            ),
            const Divider(),
            ...savedChats.map((chat) {
              return ListTile(
                title: Text(chat.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () {
                    setState(() {
                      savedChats.removeWhere((c) => c.id == chat.id);
                      if (currentChatId == chat.id) startNewChat(initial: true);
                    });
                    saveChats();
                  },
                ),
                onTap: () {
                  setState(() {
                    messages = List.from(chat.messages);
                    currentChatId = chat.id;
                  });
                  Navigator.pop(context);
                  _scrollToBottom();
                },
              );
            }),
          ],
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: scroll,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final m = messages[index];

                    if (m.isUser && m.imagePath != null) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(File(m.imagePath!), width: double.infinity, fit: BoxFit.cover),
                            ),
                            if (m.text.isNotEmpty && m.text != 'Please solve this question')
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: SelectableText(m.text, style: TextStyle(fontSize: 15, height: 1.4, color: isDark ? Colors.white : Colors.black87)),
                              ),
                          ],
                        ),
                      );
                    }

                    return Align(
                      alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(14),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
                        decoration: BoxDecoration(
                          color: m.isUser ? const Color(0xFF1E88E5) : (isDark ? Colors.grey.shade800 : Colors.grey.shade100),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            m.isUser
                                ? Text(m.text, style: const TextStyle(color: Colors.white, height: 1.45))
                                : SelectableText.rich(
                                    TextSpan(children: buildTextWithLinks(m.text, color: isDark ? Colors.white : Colors.black87)),
                                  ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!m.isUser)
                                  IconButton(
                                    icon: const Icon(Icons.copy, size: 18),
                                    onPressed: () {
                                      Clipboard.setData(ClipboardData(text: m.text));
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied')));
                                    },
                                  ),
                                IconButton(
                                  icon: Icon(Icons.delete_outline, size: 18, color: m.isUser ? Colors.white70 : Colors.red),
                                  onPressed: () => deleteMessage(m.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (selectedImage != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(selectedImage!, height: 60, width: 60, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Image selected')),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => selectedImage = null)),
                    ],
                  ),
                ),
              if (loading)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('AOOR AI is thinking...'),
                      const SizedBox(width: 16),
                      TextButton(onPressed: stopResponse, child: const Text('Stop', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade900 : Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -2))],
                ),
                child: Row(
                  children: [
                    IconButton(icon: const Icon(Icons.image, color: Color(0xFF1E88E5)), onPressed: showImageSourceDialog),
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        decoration: const InputDecoration(hintText: 'Ask anything or upload a question...', border: InputBorder.none),
                        maxLines: 4,
                        minLines: 1,
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.send, color: Color(0xFF1E88E5)), onPressed: loading ? null : () => sendMessage()),
                  ],
                ),
              ),
            ],
          ),
          if (showScrollButton)
            Positioned(
              bottom: 90,
              right: 16,
              child: FloatingActionButton(
                mini: true,
                backgroundColor: const Color(0xFF1E88E5),
                onPressed: _scrollToBottom,
                child: const Icon(Icons.arrow_downward, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
