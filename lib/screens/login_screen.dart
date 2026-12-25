
import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../models/app_user.dart';
import 'admin_screen.dart';
import 'shop_screen.dart';

const Color luxuryRose = Color(0xffb87583);
const Color luxuryDark = Color(0xff49343b);
const Color luxuryCream = Color(0xfffaf6f2);
const Color luxuryGold = Color(0xffbd9b70);

class LoginScreen extends StatefulWidget {
  final void Function(AppUser) onLogin;
  final AppUser? user;
  final VoidCallback onLogout;

  const LoginScreen({
    super.key,
    required this.onLogin,
    required this.user,
    required this.onLogout,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();

  bool register = false;
  bool busy = false;
  bool hidePassword = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: luxuryDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> submit() async {
    final enteredEmail = email.text.trim().toLowerCase();
    final enteredPassword = password.text;
    final enteredName = name.text.trim();

    if (enteredEmail.isEmpty ||
        enteredPassword.isEmpty ||
        (register && enteredName.isEmpty)) {
      message('يرجى تعبئة جميع الحقول');
      return;
    }

    if (!enteredEmail.contains('@') ||
        !enteredEmail.contains('.')) {
      message('يرجى إدخال بريد إلكتروني صحيح');
      return;
    }

    if (register && enteredPassword.length < 6) {
      message('كلمة المرور يجب ألا تقل عن 6 أحرف');
      return;
    }

    setState(() => busy = true);

    try {
      if (register) {
        final created = await AppDatabase.instance.register(
          enteredName,
          enteredEmail,
          enteredPassword,
        );

        if (!mounted) return;

        setState(() => busy = false);

        if (!created) {
          message('البريد الإلكتروني مستخدم مسبقاً');
          return;
        }

        message('تم إنشاء الحساب بنجاح');

        setState(() {
          register = false;
          password.clear();
        });

        return;
      }

      final signedIn = await AppDatabase.instance.login(
        enteredEmail,
        enteredPassword,
      );

      if (!mounted) return;

      setState(() => busy = false);

      if (signedIn == null) {
        message('البريد الإلكتروني أو كلمة المرور غير صحيحة');
        return;
      }

      widget.onLogin(signedIn);
    } catch (error) {
      if (!mounted) return;
      setState(() => busy = false);
      message('تعذر إكمال العملية، حاولي مرة أخرى');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user != null) {
      if (widget.user!.role == UserRole.admin) {
        return _AdminAccessScreen(
          user: widget.user!,
          onLogout: widget.onLogout,
        );
      }

      return ShopScreen(
        user: widget.user!,
        onLogout: widget.onLogout,
      );
    }

    return Scaffold(
      backgroundColor: luxuryCream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 25,
                      vertical: 22,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 430,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 15),

                          // BRAND IDENTITY
                          Container(
                            width: 105,
                            height: 105,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xfff0dfe0),
                              border: Border.all(
                                color: luxuryGold.withValues(alpha: 0.6),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: luxuryRose.withValues(alpha: 0.12),
                                  blurRadius: 25,
                                  spreadRadius: 3,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.spa_outlined,
                              color: luxuryRose,
                              size: 54,
                            ),
                          ),

                          const SizedBox(height: 22),

                          const Text(
                            'HUDA BEAUTY',
                            style: TextStyle(
                              fontSize: 29,
                              letterSpacing: 5,
                              fontWeight: FontWeight.w600,
                              color: luxuryDark,
                            ),
                          ),

                          const SizedBox(height: 9),

                          const Text(
                            'THE ART OF BEAUTY',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 4,
                              color: luxuryGold,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 35),

                          // FORM CARD
                          Container(
                            padding: const EdgeInsets.all(23),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                color: const Color(0xffeee4df),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: luxuryDark.withValues(alpha: 0.06),
                                  blurRadius: 25,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  register
                                      ? 'CREATE YOUR ACCOUNT'
                                      : 'WELCOME BACK',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: luxuryDark,
                                    fontSize: 19,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  register
                                      ? 'Join our world of beauty and elegance'
                                      : 'Discover your beauty. Define your elegance.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.black45,
                                    fontSize: 11,
                                  ),
                                ),

                                const SizedBox(height: 27),

                                if (register) ...[
                                  _LuxuryField(
                                    controller: name,
                                    label: 'Full Name',
                                    icon: Icons.person_outline,
                                  ),
                                  const SizedBox(height: 15),
                                ],

                                _LuxuryField(
                                  controller: email,
                                  label: 'Email Address',
                                  icon: Icons.email_outlined,
                                  keyboardType:
                                      TextInputType.emailAddress,
                                ),

                                const SizedBox(height: 15),

                                _LuxuryField(
                                  controller: password,
                                  label: 'Password',
                                  icon: Icons.lock_outline,
                                  obscureText: hidePassword,
                                  suffix: IconButton(
                                    onPressed: () {
                                      setState(() {
                                        hidePassword = !hidePassword;
                                      });
                                    },
                                    icon: Icon(
                                      hidePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: luxuryRose,
                                      size: 20,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 25),

                                SizedBox(
                                  height: 53,
                                  child: ElevatedButton(
                                    onPressed: busy ? null : submit,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: luxuryRose,
                                      foregroundColor: Colors.white,
                                      elevation: 3,
                                      shadowColor:
                                          luxuryRose.withValues(alpha: 0.3),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: busy
                                        ? const SizedBox(
                                            height: 22,
                                            width: 22,
                                            child:
                                                CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Text(
                                            register
                                                ? 'CREATE ACCOUNT'
                                                : 'SIGN IN',
                                            style: const TextStyle(
                                              letterSpacing: 2,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                  ),
                                ),

                                const SizedBox(height: 17),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      register
                                          ? 'Already have an account?'
                                          : "Don't have an account?",
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: busy
                                          ? null
                                          : () {
                                              setState(() {
                                                register = !register;
                                                password.clear();
                                              });
                                            },
                                      child: Text(
                                        register
                                            ? 'Sign In'
                                            : 'Create Account',
                                        style: const TextStyle(
                                          color: luxuryRose,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 25),

                          const Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: Color(0xffe5d6ce),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Text(
                                  'BEAUTY BEGINS HERE',
                                  style: TextStyle(
                                    fontSize: 9,
                                    letterSpacing: 2,
                                    color: luxuryGold,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: Color(0xffe5d6ce),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          const Text(
                            'HUDA BEAUTY',
                            style: TextStyle(
                              color: luxuryDark,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'A touch of elegance in every detail.',
                            style: TextStyle(
                              color: Colors.black45,
                              fontSize: 10,
                            ),
                          ),

                          const SizedBox(height: 15),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// LUXURY INPUT FIELD

class _LuxuryField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final Widget? suffix;
  final TextInputType? keyboardType;

  const _LuxuryField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.suffix,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: luxuryDark,
        fontSize: 13,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: luxuryRose,
          size: 20,
        ),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xfffaf7f5),
        labelStyle: const TextStyle(
          color: Colors.black45,
          fontSize: 12,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 17,
          horizontal: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xffeee4df),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: luxuryRose,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}

// ADMIN WELCOME SCREEN

class _AdminAccessScreen extends StatelessWidget {
  final AppUser user;
  final VoidCallback onLogout;

  const _AdminAccessScreen({
    required this.user,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: luxuryCream,
      appBar: AppBar(
        backgroundColor: luxuryCream,
        elevation: 0,
        title: const Text(
          'HUDA BEAUTY',
          style: TextStyle(
            color: luxuryDark,
            letterSpacing: 2,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: onLogout,
            icon: const Icon(
              Icons.logout,
              color: luxuryRose,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 430,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 15),

                  // ADMIN HERO
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 30,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xffb87583),
                          Color(0xff81515e),
                          Color(0xff49343b),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: luxuryDark.withValues(alpha: 0.18),
                          blurRadius: 20,
                          offset: const Offset(0, 9),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 82,
                          height: 82,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.13),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: luxuryGold.withValues(alpha: 0.8),
                              width: 1.3,
                            ),
                          ),
                          child: const Icon(
                            Icons.workspace_premium_outlined,
                            size: 43,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'WELCOME TO THE\nWORLD OF HUDA',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            height: 1.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2,
                          ),
                        ),

                        const SizedBox(height: 13),

                        Text(
                          'Hello, ${user.name}',
                          style: const TextStyle(
                            color: Color(0xffffe8df),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 9),

                        const Text(
                          'Your beauty business, your control.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 35),

                  const Text(
                    'CHOOSE YOUR DESTINATION',
                    style: TextStyle(
                      color: luxuryDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      letterSpacing: 1.5,
                    ),
                  ),

                  const SizedBox(height: 7),

                  const Text(
                    'Where would you like to go today?',
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 20),

                  _AdminChoiceCard(
                    icon: Icons.shopping_bag_outlined,
                    title: 'THE BEAUTY STORE',
                    subtitle:
                        'Explore products and experience the store.',
                    number: '01',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ShopScreen(
                            user: user,
                            onLogout: onLogout,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  _AdminChoiceCard(
                    icon: Icons.dashboard_customize_outlined,
                    title: 'ADMIN DASHBOARD',
                    subtitle:
                        'Manage products, customers and your business.',
                    number: '02',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AdminScreen(
                            user: user,
                            onLogout: onLogout,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 35),

                  const Center(
                    child: Text(
                      'HUDA BEAUTY  •  EST. WITH ELEGANCE',
                      style: TextStyle(
                        color: luxuryGold,
                        fontSize: 9,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ADMIN DESTINATION CARD

class _AdminChoiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String number;
  final VoidCallback onTap;

  const _AdminChoiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.number,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: const Color(0xffeee3dd),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 57,
                height: 57,
                decoration: BoxDecoration(
                  color: const Color(0xfff7e9e8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  color: luxuryRose,
                  size: 27,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      number,
                      style: const TextStyle(
                        color: luxuryGold,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      title,
                      style: const TextStyle(
                        color: luxuryDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 10,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                color: luxuryRose,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
