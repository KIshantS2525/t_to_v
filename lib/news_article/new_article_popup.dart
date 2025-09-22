import 'package:flutter/material.dart';

import 'news_article_result.dart';

// Reuse the palette for consistency
const Color kDialogBg = Color(0xFFF2EDE4);
const Color kAccent = Color(0xFF6CB28D); // ✅ Changed to green
const Color kText = Color(0xFF3F414E);
const Color kInputBg = Colors.white;

class NewsArticlePopup extends StatefulWidget {
  const NewsArticlePopup({Key? key}) : super(key: key);

  @override
  State<NewsArticlePopup> createState() => _NewsArticlePopupState();
}

class _NewsArticlePopupState extends State<NewsArticlePopup> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _urlController = TextEditingController();

  bool _loading = false;
  String selectedLang = 'english';

  final List<String> _languages = [
    "English", "Hindi", "Urdu", "Gujarati", "Marathi", "Malayalam",
    "Tamil", "Telugu", "Kannada", "Bengali", "Assamese", "Oriya",
    "Punjabi", "Bhojpuri"
  ];

  void _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _loading = true);
      await Future.delayed(const Duration(seconds: 1));
      setState(() => _loading = false);
      Navigator.of(context).pop();
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (context) => NewsArticleResultPage(
            url: _urlController.text.trim(),
            language: selectedLang,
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
                      "Article Link",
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
                          return "Please enter the article URL";
                        }
                        return null;
                      },
                      style: TextStyle(color: kText),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: kInputBg,
                        labelText: 'Article URL',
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
                    const SizedBox(height: 18.0),

                    /// ✅ Wrapped with Theme to customize popup menu background
                    Theme(
                      data: Theme.of(context).copyWith(
                        canvasColor: kDialogBg, // << Custom dropdown menu color
                      ),
                      child: DropdownButtonFormField<String>(
                        value: selectedLang,
                        menuMaxHeight: 300,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a language';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => selectedLang = value);
                          }
                        },
                        isExpanded: true,
                        icon: Icon(Icons.keyboard_arrow_down, color: kText),
                        items: _languages.map((lang) {
                          return DropdownMenuItem(
                            value: lang.toLowerCase(),
                            child: Text(lang, style: TextStyle(color: kText)),
                          );
                        }).toList(),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: kInputBg,
                          labelText: 'Target Language',
                          labelStyle: TextStyle(color: kText),
                          prefixIcon: Icon(Icons.language, color: kText),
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
                    ),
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
                            : const Text('Go', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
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
