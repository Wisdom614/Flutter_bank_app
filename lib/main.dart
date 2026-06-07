import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'services/firebase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const BankAuthApp());
}

String _firebaseAuthErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'user-not-found':
        return 'No account found with that email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'That email is already in use.';
      case 'weak-password':
        return 'The password is too weak.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }
  return 'Authentication failed. Please try again.';
}

class AppColors {
  static const deepForest = Color(0xFF0B3C2D);
  static const deepTeal = Color(0xFF0D3A2F);
  static const mediumSage = Color(0xFF235347);
  static const softAmber = Color(0xFFF3A93B);
  static const warmCream = Color(0xFFF1F5E8);
  static const softMint = Color(0xFFDFE8D4);
  static const charcoal = Color(0xFF1A1A1A);
  static const mutedSage = Color(0xFF76847B);
  static const softRed = Color(0xFFE75C5C);
  static const standardGreen = Color(0xFF4CAF50);
}

class BankAuthApp extends StatelessWidget {
  const BankAuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GreenBank',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.warmCream,
        primaryColor: AppColors.deepForest,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.deepForest,
          primary: AppColors.deepForest,
          secondary: AppColors.softAmber,
          surface: Colors.white,
          onPrimary: AppColors.warmCream,
          onSecondary: AppColors.charcoal,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.mediumSage,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      initialRoute: SplashPage.routeName,
      routes: {
        SplashPage.routeName: (_) => const SplashPage(),
        AuthPage.routeName: (_) => const AuthPage(),
        RecoveryPage.routeName: (_) => const RecoveryPage(),
        BankHomePage.routeName: (_) => const BankHomePage(),
        QuizPlaceholderPage.routeName: (_) => const QuizPlaceholderPage(),
      },
    );
  }
}

class SplashPage extends StatefulWidget {
  static const routeName = '/';
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      final route = FirebaseService.auth.currentUser != null ? BankHomePage.routeName : AuthPage.routeName;
      Navigator.pushReplacementNamed(context, route);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const Icon(Icons.account_balance, size: 50, color: AppColors.softAmber),
              const SizedBox(height: 28),
              const Text(
                'GreenBank',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Secure, friendly banking for every user.\n'
                'Login, sign up, and recover your account with a beautiful auth experience.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: AppColors.charcoal,
                ),
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.lock_outline, size: 32, color: AppColors.deepForest),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'A gentle launch into your banking experience. Touch start to continue to auth screens.',
                        style: TextStyle(color: AppColors.deepForest, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () {
                  Navigator.pushReplacementNamed(context, AuthPage.routeName);
                },
                child: const Text('Start Now'),
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  'Designed with your auth journey in mind',
                  style: TextStyle(color: AppColors.mutedSage),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthPage extends StatefulWidget {
  static const routeName = '/auth';
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool showLogin = true;

  void _selectTab(bool login) {
    setState(() {
      showLogin = login;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Welcome back',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.help_outline, color: AppColors.mediumSage),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Auth screens are ready. Firebase integration will come next.')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Use your email to sign in or create your account quickly.',
                style: TextStyle(fontSize: 16, color: AppColors.mutedSage),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    _buildTabButton('Login', showLogin, () => _selectTab(true)),
                    _buildTabButton('Sign up', !showLogin, () => _selectTab(false)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: showLogin ? const LoginForm() : const SignUpForm(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Expanded _buildTabButton(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: active ? AppColors.deepForest : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? AppColors.warmCream : AppColors.deepForest,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both email and password.')),
      );
      return;
    }

    try {
      await FirebaseService.signIn(email, password);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, BankHomePage.routeName);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_firebaseAuthErrorMessage(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('login'),
      children: [
        _buildField(label: 'Email', icon: Icons.email_outlined, controller: _emailController, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        _buildField(
          label: 'Password',
          icon: Icons.lock_outline,
          controller: _passwordController,
          obscureText: _hidePassword,
          suffixIcon: IconButton(
            icon: Icon(_hidePassword ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _hidePassword = !_hidePassword),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, RecoveryPage.routeName);
              },
              child: const Text('Forgot password?'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _login,
          style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: const Text('Sign In'),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.warmCream,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.softMint),
          ),
          child: const Text(
            'A friendly login experience with recovery prepared. Next step: connect these forms to Firebase auth.',
            style: TextStyle(color: AppColors.charcoal),
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.mediumSage),
        suffixIcon: suffixIcon,
      ),
    );
  }
}

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _recoveryController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _recoveryController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;
    if (email.isEmpty || password.isEmpty || confirm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields.')),
      );
      return;
    }
    if (password != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match.')),
      );
      return;
    }
    final recoveryEmail = _recoveryController.text.trim();

    try {
      final credential = await FirebaseService.signUp(email, password);
      await FirebaseService.createUserProfile(
        credential.user!,
        recoveryEmail: recoveryEmail.isEmpty ? null : recoveryEmail,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(recoveryEmail.isEmpty
            ? 'Account created successfully. You can now sign in.'
            : 'Account created successfully with recovery email saved.')),
      );
      Navigator.pushReplacementNamed(context, BankHomePage.routeName);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_firebaseAuthErrorMessage(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('signup'),
      children: [
        _buildField(label: 'Email', icon: Icons.email_outlined, controller: _emailController, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        _buildField(
          label: 'Password',
          icon: Icons.lock_outline,
          controller: _passwordController,
          obscureText: _hidePassword,
          suffixIcon: IconButton(
            icon: Icon(_hidePassword ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _hidePassword = !_hidePassword),
          ),
        ),
        const SizedBox(height: 16),
        _buildField(label: 'Confirm password', icon: Icons.lock_outline, controller: _confirmController, obscureText: true),
        const SizedBox(height: 16),
        _buildField(
          label: 'Recovery email (optional)',
          icon: Icons.mail_outline,
          controller: _recoveryController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: _signUp,
          style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: const Text('Create Account'),
        ),
        const SizedBox(height: 18),
        Text(
          'Recovery email gives you a second way to restore access if you forget your password.',
          style: TextStyle(color: AppColors.mutedSage),
        ),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.mediumSage),
        suffixIcon: suffixIcon,
      ),
    );
  }
}

class RecoveryPage extends StatefulWidget {
  static const routeName = '/recovery';
  const RecoveryPage({super.key});

  @override
  State<RecoveryPage> createState() => _RecoveryPageState();
}

class _RecoveryPageState extends State<RecoveryPage> {
  final _emailController = TextEditingController();
  final _recoveryController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _recoveryController.dispose();
    super.dispose();
  }

  Future<void> _sendRecovery() async {
    final email = _emailController.text.trim();
    final recovery = _recoveryController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide your account email.')),
      );
      return;
    }

    try {
      await FirebaseService.sendPasswordReset(email);
      if (recovery.isNotEmpty) {
        final currentUser = FirebaseService.auth.currentUser;
        if (currentUser != null) {
          await FirebaseService.updateRecoveryEmail(currentUser.uid, recovery);
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password reset link sent to $email.')),
      );
      Navigator.pop(context);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_firebaseAuthErrorMessage(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recovery Email'),
        backgroundColor: AppColors.deepTeal,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Restore access gracefully',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Set a recovery email that can be used if you forget your password.',
              style: TextStyle(fontSize: 16, color: AppColors.mutedSage),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Account email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _recoveryController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Recovery email',
                prefixIcon: Icon(Icons.alternate_email_outlined),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _sendRecovery,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              child: const Text('Save recovery email'),
            ),
            const SizedBox(height: 14),
            Text(
              'This screen is a mock auth flow placeholder. Firebase wiring comes next so the experience is complete.',
              style: TextStyle(color: AppColors.mutedSage),
            ),
          ],
        ),
      ),
    );
  }
}

class BankHomePage extends StatelessWidget {
  static const routeName = '/home';
  const BankHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseService.auth.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('GreenBank Dashboard'),
        backgroundColor: AppColors.deepForest,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseService.signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AuthPage.routeName);
              }
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: currentUser == null
            ? const Center(child: Text('No authenticated user found.'))
            : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseService.userProfileStream(currentUser.uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final data = snapshot.data?.data();
                  final email = currentUser.email ?? 'user';
                  final savingsValue = (data?['savingsBalance'] as num?)?.toDouble() ?? 4800.0;
                  final dailyValue = (data?['dailySpending'] as num?)?.toDouble() ?? 89.5;
                  final savings = '\$${savingsValue.toStringAsFixed(2)}';
                  final daily = '\$${dailyValue.toStringAsFixed(2)}';
                  final quickActions = data?['quickActions'] as String? ?? 'Transfer, statements, quiz';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, $email',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Welcome to your bank overview. Your secure auth journey is complete.',
                        style: TextStyle(fontSize: 16, color: AppColors.mutedSage),
                      ),
                      const SizedBox(height: 22),
                      _infoCard(
                        title: 'Savings Balance',
                        value: savings,
                        icon: Icons.savings,
                        color: AppColors.mediumSage,
                      ),
                      const SizedBox(height: 18),
                      _infoCard(
                        title: 'Daily Spending',
                        value: daily,
                        icon: Icons.shopping_cart_outlined,
                        color: AppColors.softAmber,
                      ),
                      const SizedBox(height: 18),
                      _infoCard(
                        title: 'Quick actions',
                        value: quickActions,
                        icon: Icons.flash_on_outlined,
                        color: AppColors.deepTeal,
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, QuizPlaceholderPage.routeName);
                        },
                        icon: const Icon(Icons.quiz_outlined),
                        label: const Text('Open Quiz Game'),
                        style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepForest.withAlpha(20),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: color.withAlpha(46),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuizPlaceholderPage extends StatelessWidget {
  static const routeName = '/quiz';
  const QuizPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Game'),
        backgroundColor: AppColors.mediumSage,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Bank Quiz', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Text(
              'A simple financial quiz to make the banking experience more playful. This placeholder is ready for your game content.',
              style: TextStyle(fontSize: 16, color: AppColors.mutedSage),
            ),
            SizedBox(height: 26),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(22))),
              child: Padding(
                padding: EdgeInsets.all(22),
                child: Text(
                  'Question 1: What does APR stand for?\n\n'
                  'Question 2: What is the safest way to store your password?\n\n'
                  'Question 3: Which color represents a successful transfer?',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
