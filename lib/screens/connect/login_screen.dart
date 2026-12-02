// The sign-in form of the Connect tab. It checks that the email looks like
// an email and that the password is long enough, then signs the user in.
// There is no server yet, so any valid email and password are accepted and
// the page says so above the form.

import 'package:flutter/material.dart';

import 'package:final_project/data/auth_store.dart';
import 'package:final_project/screens/connect/register_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/primary_button.dart';
import 'package:final_project/widgets/section_label.dart';

/// The line that tells the user the sign-in is only a preview.
const String signInPreviewNote =
    'Preview: no real account yet. Any valid email and password works. '
    'Real sign-in comes with Firebase.';

/// The sign-in page shown when nobody is signed in.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onSignedIn});

  /// Called after a successful sign-in, so the Connect page can show the
  /// chats instead of this form.
  final VoidCallback onSignedIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

/// Holds the two text fields of the sign-in form.
class _LoginScreenState extends State<LoginScreen> {
  /// Checks the two fields of the form together.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  /// Holds the email the user typed.
  final TextEditingController _emailController = TextEditingController();

  /// Holds the password the user typed.
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Signs the user in when both fields are valid.
  void _signIn() {
    FormState? form = _formKey.currentState;
    if (form == null) {
      return;
    }
    // The form exists here, so its fields can be validated.
    if (!form.validate()) {
      return;
    }
    String email = _emailController.text.trim();
    AuthStore.instance.signIn(email, nameFromEmail(email));
    widget.onSignedIn();
  }

  /// Opens the register page, and lets the Connect page know when the new
  /// account is signed in.
  Future<void> _openRegister() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return const RegisterScreen();
        },
      ),
    );
    if (!mounted) {
      return;
    }
    if (AuthStore.instance.isSignedIn) {
      widget.onSignedIn();
    }
  }

  /// Builds the preview note above the form.
  Widget _buildPreviewNote() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: const Text(
        signInPreviewNote,
        style: TextStyle(color: AppColors.primaryDark, fontSize: 13),
      ),
    );
  }

  /// Builds the sign-in form card.
  Widget _buildFormCard() {
    return AppCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel(text: 'Sign in'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              validator: validateEmail,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'you@example.com',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              validator: validatePassword,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(label: 'Sign in', onPressed: _signIn),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedActionButton(
                label: 'Create account',
                onPressed: _openRegister,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPreviewNote(),
          const SizedBox(height: 12),
          _buildFormCard(),
        ],
      ),
    );
  }
}

/// Checks that the text looks like an email address. The pattern asks for
/// some text, an @, more text, a dot and at least two more letters.
String? validateEmail(String? value) {
  String email = '';
  if (value != null) {
    email = value.trim();
  }
  if (email.isEmpty) {
    return 'Enter your email';
  }
  RegExp emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$');
  if (!emailPattern.hasMatch(email)) {
    return 'Enter a valid email, for example you@example.com';
  }
  return null;
}

/// Checks that the password is at least six characters long.
String? validatePassword(String? value) {
  String password = '';
  if (value != null) {
    password = value;
  }
  if (password.length < 6) {
    return 'Use at least 6 characters';
  }
  return null;
}

/// Returns a display name from an email, so 'sara@example.com' becomes
/// 'Sara'. It is only used until the user gives a real name.
String nameFromEmail(String email) {
  int atSign = email.indexOf('@');
  if (atSign <= 0) {
    return email;
  }
  String prefix = email.substring(0, atSign);
  return '${prefix[0].toUpperCase()}${prefix.substring(1)}';
}
