import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:email_otp/email_otp.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:t_to_v/welcome_screen.dart';
import 'main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'global.dart' as globals;
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _emailController = TextEditingController();

  String _enteredOtp = "";
  bool _showOtp = false;
  bool _isSending = false;
  

  @override
  void initState() {
    super.initState();
    // Add listener to email controller to rebuild UI when text changes
    _emailController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // Fixed email validation - now accepts all valid email formats, not just Gmail
  bool get _emailIsValid {
    final email = _emailController.text.trim();
    if (email.isEmpty) return false;

    // More comprehensive email regex that accepts all valid email formats
    return RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$", caseSensitive: false)
        .hasMatch(email);
  }
Future<void> _saveUserToFirestore(
  String uid,
  String email, {
  String? name,
  String? loginMethod,
}) async {
  final userDoc = FirebaseFirestore.instance.collection("users").doc(uid);

  final docSnapshot = await userDoc.get();

  if (!docSnapshot.exists) {
    // ✅ First time login → create new doc with 20 credits
    await userDoc.set({
      "email": email,
      "name": name ?? "",
      "loginMethod": loginMethod ?? "email_otp",
      "credits": 20, // <-- initial credits
      "createdAt": FieldValue.serverTimestamp(),
      "lastLogin": FieldValue.serverTimestamp(),
    });
  } else {
    // ✅ Returning login → update lastLogin only
    await userDoc.update({
      "lastLogin": FieldValue.serverTimestamp(),
    });
  }
}

  Future<void> _startOtpFlow() async {
    final email = _emailController.text.trim();
    if (!_emailIsValid) {
      _showAlert("Invalid Email", "Please enter a valid email address.");
      return;
    }
    setState(() => _isSending = true);
    bool sent = await EmailOTP.sendOTP(email: email);
    setState(() => _isSending = false);
    if (sent) {
      setState(() {
        _showOtp = true;
        _enteredOtp = "";
      });
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("OTP has been sent to your email.")));
    } else {
      _showAlert("Failed", "OTP could not be sent. Please check your connection or try again later.");
    }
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
    if (clipboardText.length == 6 && RegExp(r'^\d{6}$').hasMatch(clipboardText)) {
      _showCustomAlert(
        'Paste OTP',
        'Long-press one of the OTP boxes and select Paste to autofill.',
        AppColors.offWhite2,
        Colors.black87,
      );
    } else {
      _showCustomAlert(
        'Paste Error',
        'Clipboard does not contain a valid 6-digit OTP.',
        AppColors.offWhite2,
        Colors.red[800]!,
      );
    }
  }

  Future<void> _verifyOtpAndLogin(BuildContext context) async {
    String otp = _enteredOtp.trim();
    if (otp.length != 6 || !RegExp(r'^\d{6}$').hasMatch(otp)) {
      _showAlert("Invalid OTP", "Please enter the 6-digit OTP.");
      return;
    }
    final result = await EmailOTP.verifyOTP(otp: otp);
    // if (result) {
    //   Navigator.pushReplacement(
    //     context,
    //     MaterialPageRoute(
    //         builder: (context) =>
    //             WelcomeScreen(username: _emailController.text.trim())),
    //   );
    // } else {
    //   _showAlert("Verification Failed", "The OTP entered is incorrect or has expired.");
    // }
   if (result) {
  final uid = _emailController.text.trim();

  await _saveUserToFirestore(
    uid,
    _emailController.text.trim(),
    loginMethod: "email_otp",
  );
  globals.userEmail = _emailController.text.trim();

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) =>
          WelcomeScreen(username: _emailController.text.trim()),
    ),
  );
} else {
  _showAlert("Verification Failed", "The OTP entered is incorrect or has expired.");
}

  }

  void _showAlert(String title, String message) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFFF0F0F0), // Set custom background color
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


  void _showCustomAlert(
      String title,
      String message,
      Color bgColor,
      Color fgColor,
      ) {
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
            style: TextButton.styleFrom(
              foregroundColor: fgColor,
            ),
          ),
        ],
      ),
    );
  }
Future<void> _googleSignIn(BuildContext context) async {
  try {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

    if (googleUser == null) {
      // User cancelled sign-in
      return;
    }

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

    final AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final UserCredential userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);

//     final user = userCredential.user;

//     if (user != null) {
//   await _saveUserToFirestore(
//     user.uid,
//     user.email ?? "unknown",
//     name: user.displayName,
//     loginMethod: "google",
//   );
// globals.userEmail = user.email;
//   Navigator.pushReplacement(
//     context,
//     MaterialPageRoute(
//       builder: (context) => WelcomeScreen(
//         username: user.displayName ?? user.email ?? "Google User",
//       ),
//     ),
//   );
// }
final user = userCredential.user;

if (user != null) {
  final uid = user.email ?? user.uid; // Use email as UID if available

  await FirebaseFirestore.instance
      .collection('users')
      .doc(uid) // set email as the document ID
      .set({
        'uid': uid,
        'email': user.email ?? "unknown",
        'name': user.displayName,
      "credits": 20, // <-- initial credits
      "createdAt": FieldValue.serverTimestamp(),
      "lastLogin": FieldValue.serverTimestamp(),
        'loginMethod': "google",
      }, SetOptions(merge: true)); // merge to avoid overwriting existing fields

  globals.userEmail = user.email;

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => WelcomeScreen(
        username: user.displayName ?? user.email ?? "Google User",
      ),
    ),
  );
}

  } catch (e) {
    _showAlert("Google Sign-In Failed", e.toString());
  }
}

  @override
  Widget build(BuildContext context) {
    final otpIsValid = _enteredOtp.length == 6 && RegExp(r'^\d{6}$').hasMatch(_enteredOtp);
    final bool showMainButton = _showOtp && otpIsValid;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.offWhite2,
                Color(0xFFFFF6ED),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                flex: 4,
                child: Image.asset(
                  'assets/4.png',
                  width: double.infinity,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              Expanded(
                flex: 6,
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  radius: const Radius.circular(8),
                  thickness: 6,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          "Login",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                            letterSpacing: 0.5,
                            color: Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
                          child: TextField(
                            controller: _emailController,
                            enabled: !_showOtp && !_isSending,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: "Email Address",
                              counterText: "",
                              prefixIcon: Icon(Icons.email, color: Colors.grey[700]),
                              // Add suffix icon to show validation status
                              suffixIcon: _emailController.text.isNotEmpty
                                  ? Icon(
                                _emailIsValid ? Icons.check_circle : Icons.error,
                                color: _emailIsValid ? Colors.green : Colors.red,
                                size: 20,
                              )
                                  : null,
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(
                                    color: AppColors.softPurple.withOpacity(0.28), width: 1.2
                                ),
                              ),
                              focusedBorder: UnderlineInputBorder(
                                borderSide: BorderSide(
                                    color: AppColors.softPurple, width: 2
                                ),
                              ),
                              disabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300, width: 1.2,
                                ),
                              ),
                            ),
                            style: TextStyle(
                              fontSize: 16,
                              color: _showOtp || _isSending ? Colors.grey[400] : Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (!_showOtp)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: ElevatedButton(
                              onPressed: (_emailIsValid && !_isSending) ? _startOtpFlow : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: (_emailIsValid && !_isSending)
                                    ? AppColors.softPurple
                                    : Colors.grey.shade400,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                minimumSize: const Size.fromHeight(48),
                              ),
                              child: _isSending
                                  ? const SizedBox(
                                height: 20, width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.0,
                                ),
                              )
                                  : const Text(
                                "Send OTP",
                                style: TextStyle(fontSize: 15, color: Colors.white),
                              ),
                            ),
                          ),
                        if (_showOtp)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Enter OTP",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: _pasteOtp,
                                    icon: Icon(Icons.paste, color: AppColors.softPurple),
                                    label: Text(
                                      "Paste OTP",
                                      style: TextStyle(
                                        color: AppColors.softPurple,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      minimumSize: Size(10, 32),
                                      padding: EdgeInsets.symmetric(horizontal: 4),
                                    ),
                                  ),
                                ],
                              ),
                              OtpTextField(
                                numberOfFields: 6,
                                borderColor: AppColors.softPurple,
                                focusedBorderColor: AppColors.softPurple,
                                showFieldAsBox: true,
                                borderRadius: BorderRadius.circular(10),
                                fieldWidth: 45,
                                filled: true,
                                fillColor: Colors.white,
                                cursorColor: AppColors.softPurple,
                                textStyle: const TextStyle(fontSize: 18, color: Colors.black87, letterSpacing:0),
                                onSubmit: (String otp) {
                                  setState(() {
                                    _enteredOtp = otp;
                                  });
                                },
                                onCodeChanged: (String code) {
                                  setState(() {
                                    _enteredOtp = code;
                                  });
                                },
                                enabled: true,
                                autoFocus: true,
                              ),
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  icon: Icon(Icons.arrow_back, size: 18, color: Colors.grey[600]),
                                  label: const Text("Back"),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.grey[700],
                                    padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                                  ),
                                  onPressed: _resetOtpFlow,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (showMainButton)
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () => _verifyOtpAndLogin(context),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.softPurple,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(22)),
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      minimumSize: const Size(double.infinity, 56),
                                    ),
                                    child: const Text(
                                      "Login",
                                      style: TextStyle(
                                          fontSize: 17,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        if (!showMainButton) ...[
                          const SizedBox(height: 24),
                          _orDivider(),
                          const SizedBox(height: 16),
                          _googleButton('Login with Google', () => _googleSignIn(context)),
                        ],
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

  Widget _orDivider() {
    return Row(
      children: const [
        Expanded(
          child: Divider(
            color: Colors.black26,
            thickness: 1,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'OR',
            style: TextStyle(
              color: Colors.black45,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: Colors.black26,
            thickness: 1,
          ),
        ),
      ],
    );
  }

  Widget _googleButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: Image.asset(
          'assets/google_g.jpeg',
          height: 20,
          width: 20,
        ),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          side: BorderSide(color: Colors.grey.shade300),
          backgroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}