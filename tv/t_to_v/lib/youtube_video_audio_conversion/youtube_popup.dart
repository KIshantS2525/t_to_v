import 'package:flutter/material.dart';
import 'package:t_to_v/youtube_video_audio_conversion/youtube_result.dart';

// Color palette
const Color kDialogBg = Color(0xFFF2EDE4);      // Light, warm background
const Color kAccent = Color(0xFF3F414E);        // Main accent for button
const Color kText = Color(0xFF3F414E);          // Text/icons
const Color kInputBg = Colors.white;            // For inputs

class YoutubeAudioPopup extends StatefulWidget {
  const YoutubeAudioPopup({Key? key}) : super(key: key);

  @override
  State<YoutubeAudioPopup> createState() => _YoutubeAudioPopupState();
}

class _YoutubeAudioPopupState extends State<YoutubeAudioPopup> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _urlController = TextEditingController();

  bool _loading = false;

  void _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _loading = true);
      await Future.delayed(const Duration(seconds: 1));
      setState(() => _loading = false);

      // Close the popup before navigating
      Navigator.of(context).pop();

      // Navigate to the result page, sending only the URL
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (context) => ResultPage(
            url: _urlController.text.trim(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 30.0),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Container(
          decoration: BoxDecoration(
            color: kDialogBg,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 25.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Align(
                      alignment: Alignment.topLeft,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: kAccent.withOpacity(0.07),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                          child: Icon(Icons.close, color: kAccent, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    Text(
                      "YouTube to Audio Conversion",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: kText,
                        fontSize: 19,
                      ),
                    ),
                    const SizedBox(height: 18.0),
                    TextFormField(
                      controller: _urlController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter the YouTube video URL";
                        }
                        return null;
                      },
                      style: TextStyle(color: kText),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: kInputBg,
                        labelText: 'YouTube URL',
                        labelStyle: TextStyle(color: kText),
                        prefixIcon: Icon(Icons.link, color: kText),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(color: kAccent, width: 1.2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(color: kAccent, width: 2.0),
                        ),
                      ),
                    ),
                    // --- Target Language section removed! ---

                    const SizedBox(height: 25.0),
                    Center(
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submitForm,
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: kAccent,
                          padding: const EdgeInsets.symmetric(horizontal: 50.0, vertical: 15.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          elevation: 1,
                        ),
                        child: _loading
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                            : const Text('Convert', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
