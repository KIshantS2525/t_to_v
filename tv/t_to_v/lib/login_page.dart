import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:t_to_v/welcome_screen.dart';
import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _phoneController = TextEditingController();

  String _enteredOtp = "";
  bool _showOtp = false;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _startOtpFlow() {
    String phone = _phoneController.text.trim();
    if (phone.isEmpty || !RegExp(r'^\d{10}$').hasMatch(phone)) {
      _showAlert("Invalid Number", "Please enter a valid phone number.");
      return;
    }
    setState(() {
      _showOtp = true;
      _enteredOtp = "";
    });
  }

  void _resetOtpFlow() {
    setState(() {
      _showOtp = false;
      _enteredOtp = "";
    });
  }

  Future<void> _pasteOtp() async {
    final data = await Clipboard.getData('text/plain');
    final clipboardText = data?.text?.trim() ?? '';
    if (clipboardText.length == 4 && RegExp(r'^\d{4}$').hasMatch(clipboardText)) {
      _showCustomAlert(
        'Paste OTP',
        'Long-press one of the OTP boxes and select Paste to autofill.',
        Colors.white,
        Colors.black87,
      );
    } else {
      _showCustomAlert(
        'Paste Error',
        'Clipboard does not contain a valid 4-digit OTP.',
        Colors.white,
        Colors.red[800]!,
      );
    }
  }

  void _verifyOtpAndLogin(BuildContext context) {
    String otp = _enteredOtp.trim();
    if (otp.length != 4 || !RegExp(r'^\d{4}$').hasMatch(otp)) {
      _showAlert("Invalid OTP", "Please enter the 4-digit OTP.");
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const WelcomeScreen(username: "OtpUser")),
    );
  }

  void _showAlert(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showCustomAlert(String title, String message, Color bgColor, Color fgColor) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: bgColor,
        title: Text(title, style: TextStyle(color: fgColor)),
        content: Text(message, style: TextStyle(color: fgColor)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
            style: TextButton.styleFrom(foregroundColor: fgColor),
          ),
        ],
      ),
    );
  }

  // Future<void> _googleSignIn(BuildContext context) async {
  //   try {
  //     final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
  //     if (googleUser == null) return; // user cancelled

  //     final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

  //     final credential = GoogleAuthProvider.credential(
  //       accessToken: googleAuth.accessToken,
  //       idToken: googleAuth.idToken,
  //     );

  //     UserCredential userCredential =
  //         await FirebaseAuth.instance.signInWithCredential(credential);

  //     String displayName = userCredential.user?.displayName ?? 'GoogleUser';

  //     Navigator.pushReplacement(
  //       context,
  //       MaterialPageRoute(
  //         builder: (context) => WelcomeScreen(username: displayName),
  //       ),
  //     );
  //   } catch (e) {
  //     _showAlert("Google Sign-In Failed", e.toString());
  //   }
  // }
Future<UserCredential> signInWithGoogle() async {
  final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
  final GoogleSignInAuthentication googleAuth = await googleUser!.authentication;

  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth.accessToken,
    idToken: googleAuth.idToken,
  );

  return await FirebaseAuth.instance.signInWithCredential(credential);
}
void _handleGoogleSign() async {
    try {
      GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      GoogleSignInAuthentication? googleAuth = await googleUser?.authentication;
      AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth?.accessToken, idToken: googleAuth?.idToken);
      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      log(userCredential.user!.toString());
    } catch (err) {
      log(err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final phoneIsValid = _phoneController.text.length == 10 &&
        RegExp(r'^\d{10}$').hasMatch(_phoneController.text);
    final otpIsValid = _enteredOtp.length == 4 &&
        RegExp(r'^\d{4}$').hasMatch(_enteredOtp);
    final showMainButton = _showOtp && otpIsValid;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 4,
              child: Image.asset(
                'assets/4.png',
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              flex: 6,
              child: Scrollbar(
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        "Login",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                            color: Colors.black87),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      TextField(
                        controller: _phoneController,
                        enabled: !_showOtp,
                        keyboardType: TextInputType.number,
                        maxLength: 10,
                        decoration: const InputDecoration(
                          labelText: "Phone Number",
                          prefixIcon: Icon(Icons.phone),
                          counterText: "",
                        ),
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                      const SizedBox(height: 18),
                      if (!_showOtp)
                        ElevatedButton(
                          onPressed: phoneIsValid ? _startOtpFlow : null,
                          child: const Text("Verify"),
                        ),
                      if (_showOtp)
                        Column(
                          children: [
                            OtpTextField(
                              numberOfFields: 4,
                              borderColor: Colors.purple,
                              focusedBorderColor: Colors.purple,
                              showFieldAsBox: true,
                              onSubmit: (String otp) {
                                setState(() => _enteredOtp = otp);
                              },
                            ),
                            const SizedBox(height: 10),
                            TextButton.icon(
                              icon: const Icon(Icons.paste),
                              label: const Text("Paste OTP"),
                              onPressed: _pasteOtp,
                            ),
                            TextButton.icon(
                              icon: const Icon(Icons.arrow_back),
                              label: const Text("Back"),
                              onPressed: _resetOtpFlow,
                            ),
                            if (showMainButton)
                              ElevatedButton(
                                onPressed: () => _verifyOtpAndLogin(context),
                                child: const Text("Login"),
                              ),
                          ],
                        ),
                      const SizedBox(height: 24),
                      _orDivider(),
                      const SizedBox(height: 16),
                      // _googleButton("Login with Google", () =>  signInWithGoogle()),
  _googleButton("Login with Google", () async {
  try {
    UserCredential userCredential = await signInWithGoogle();
    String displayName = userCredential.user?.displayName ?? 'GoogleUser';

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => WelcomeScreen(username: displayName),
      ),
    );
  } catch (e) {
    _showAlert("Google Sign-In Failed", e.toString());
  }
})
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orDivider() {
    return Row(
      children: const [
        Expanded(child: Divider(color: Colors.black26)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text("OR", style: TextStyle(color: Colors.black45)),
        ),
        Expanded(child: Divider(color: Colors.black26)),
      ],
    );
  }

  Widget _googleButton(String label, VoidCallback onPressed) {
    return OutlinedButton.icon(
      icon: Image.asset('assets/google_g.jpeg', height: 20),
      label: Text(label, style: const TextStyle(color: Colors.black87)),
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        side: const BorderSide(color: Colors.grey),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}
