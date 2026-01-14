import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/theme_controller.dart';
import '../widgets/gradient_button.dart';
import 'journal_list_screen.dart';

class LoginScreen extends StatefulWidget {
  final ThemeController themeController;

  const LoginScreen({super.key, required this.themeController});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _loading = false;
  bool _obscure = true;

  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));

    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _msgFromAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Email غير صحيح';
      case 'user-not-found':
        return 'الحساب غير موجود';
      case 'wrong-password':
        return 'الباسورد غلط';
      case 'invalid-credential':
        return 'Email/Password غلط';
      case 'email-already-in-use':
        return 'الإيميل مستخدم قبل';
      case 'weak-password':
        return 'الباسورد ضعيف (6 أحرف على الأقل)';
      case 'too-many-requests':
        return 'محاولات كثيرة… جرّب بعد شوية';
      case 'network-request-failed':
        return 'مشكلة نت. جرّب تاني';
      default:
        return 'Auth فشل: ${e.message ?? e.code}';
    }
  }

  SnackBar _successSnack(String msg) => SnackBar(
        content: Text(msg),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      );

  SnackBar _errorSnack(String msg) => SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      );

  Future<void> _goHome() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('logged_in', true);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => JournalListScreen(themeController: widget.themeController),
      ),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);

    setState(() => _loading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      setState(() => _loading = false);

      messenger.showSnackBar(_successSnack('Logged in successfully ✅'));
      await _goHome();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      messenger.showSnackBar(_errorSnack(_msgFromAuthError(e)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      messenger.showSnackBar(_errorSnack('Error: $e'));
    }
  }

  
  Future<void> _showCreateAccountDialog() async {
    final emailC = TextEditingController();
    final passC = TextEditingController();
    final confirmC = TextEditingController();
    final key = GlobalKey<FormState>();

    bool obscure1 = true;
    bool obscure2 = true;
    bool creating = false;

    final messenger = ScaffoldMessenger.of(context);

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          return AlertDialog(
            title: const Text('Create Account'),
            content: Form(
              key: key,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: emailC,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (v) {
                      final val = (v ?? '').trim();
                      if (val.isEmpty) return 'Email is required';
                      if (!val.contains('@')) return 'Invalid email';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passC,
                    obscureText: obscure1,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscure1 ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () =>
                            setStateDialog(() => obscure1 = !obscure1),
                      ),
                    ),
                    validator: (v) {
                      final val = v ?? '';
                      if (val.isEmpty) return 'Password is required';
                      if (val.length < 6) return 'Min 6 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: confirmC,
                    obscureText: obscure2,
                    decoration: InputDecoration(
                      labelText: 'Confirm Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscure2 ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () =>
                            setStateDialog(() => obscure2 = !obscure2),
                      ),
                    ),
                    validator: (v) {
                      final val = v ?? '';
                      if (val.isEmpty) return 'Confirm password';
                      if (val != passC.text) return 'Passwords do not match';
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: creating ? null : () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: creating
                    ? null
                    : () async {
                        if (!key.currentState!.validate()) return;

                        setStateDialog(() => creating = true);

                        
                        final nav = Navigator.of(ctx);

                        try {
                          await FirebaseAuth.instance
                              .createUserWithEmailAndPassword(
                            email: emailC.text.trim(),
                            password: passC.text,
                          );

                          if (!mounted) return;

                          nav.pop(); // 
                          messenger.showSnackBar(
                            _successSnack('Account created successfully ✅'),
                          );

                          await _goHome();
                        } on FirebaseAuthException catch (e) {
                          if (!mounted) return;
                          setStateDialog(() => creating = false);
                          messenger.showSnackBar(_errorSnack(_msgFromAuthError(e)));
                        } catch (e) {
                          if (!mounted) return;
                          setStateDialog(() => creating = false);
                          messenger.showSnackBar(_errorSnack('Error: $e'));
                        }
                      },
                child: creating
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create'),
              ),
            ],
          );
        },
      ),
    );

    emailC.dispose();
    passC.dispose();
    confirmC.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Login'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.themeController.toggle,
            icon: Icon(
              widget.themeController.mode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SlideTransition(
              position: _slide,
              child: FadeTransition(
                opacity: _fade,
                child: Card(
                  elevation: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Icon(Icons.book_rounded, size: 72, color: cs.primary),
                          const SizedBox(height: 16),

                          Text(
                            'Welcome back to Daily Journal',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Sign in to continue writing your thoughts',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: cs.onSurfaceVariant),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 28),

                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email),
                            ),
                            validator: (v) {
                              final val = (v ?? '').trim();
                              if (val.isEmpty) return 'Email is required';
                              if (!val.contains('@')) return 'Invalid email';
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscure,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock),
                              suffixIcon: IconButton(
                                icon: Icon(_obscure
                                    ? Icons.visibility
                                    : Icons.visibility_off),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                            validator: (v) {
                              final val = v ?? '';
                              if (val.isEmpty) return 'Password is required';
                              if (val.length < 6) return 'Min 6 characters';
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          GradientButton(
                            text: 'Login',
                            icon: Icons.login_rounded,
                            loading: _loading,
                            onPressed: _loading ? null : _login,
                          ),

                          const SizedBox(height: 12),

                          OutlinedButton.icon(
                            onPressed: _showCreateAccountDialog,
                            icon: const Icon(Icons.person_add_alt_1),
                            label: const Text('Create new account'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}