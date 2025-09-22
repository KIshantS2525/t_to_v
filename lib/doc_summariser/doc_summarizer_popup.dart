import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import 'doc_summarizer_result.dart';

// Styling
const Color kDialogBg = Color(0xFFF2EDE4);
const Color kAccent = Color(0xFF8E97FD);
const Color kText = Color(0xFF3F414E);

// Language options
final List<String> _languages = [
  "English", "Hindi", "Urdu", "Gujarati", "Marathi", "Malayalam",
  "Tamil", "Telugu", "Kannada", "Bengali", "Assamese", "Oriya", "Punjabi", "Bhojpuri"
];

class DocSummariserPopup extends StatefulWidget {
  const DocSummariserPopup({Key? key}) : super(key: key);

  @override
  State<DocSummariserPopup> createState() => _DocSummariserPopupState();
}

class _DocSummariserPopupState extends State<DocSummariserPopup> {
  String? fileName;
  String selectedLang = "English";
  String? _errorText;

  Future<void> pickPdf() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.extension == 'pdf') {
        setState(() {
          fileName = result.files.single.name;
          _errorText = null;
        });

        Navigator.of(context).pop();
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder: (context) => DocSummaryResultPage(
              fileName: result.files.single.name,
              filePath: result.files.single.path!,
              selectedLang: selectedLang,
            ),
          ),
        );
      } else if (result != null) {
        setState(() {
          _errorText = "Only PDF files are allowed.";
        });
      }
    } catch (e) {
      setState(() {
        _errorText = "Error picking file: $e";
      });
    }
  }

  Widget _buildPreviewBox() {
    return Container(
      height: 180,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 22),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kAccent.withOpacity(0.13), width: 1.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Image.asset(
          'assets/04.png', // Ensure the image exists in assets folder
          width: 120,
          height: 120,
          fit: BoxFit.contain,
          color: Colors.black.withOpacity(0.15),
          colorBlendMode: BlendMode.srcATop,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 38),
      child: Container(
        padding: EdgeInsets.zero,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.transparent,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 18)
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: kDialogBg,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.060),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24.0, vertical: 18.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: Container(
                        decoration: const BoxDecoration(
                            color: Colors.white, shape: BoxShape.circle),
                        child: IconButton(
                          icon: const Icon(Icons.close, color: kAccent),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      "Upload PDF Document",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: kText,
                        letterSpacing: 0.1,
                      ),
                    ),
                    _buildPreviewBox(),

                    // Error message (if any)
                    if (_errorText != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6.0, left: 4.0),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.red, size: 18),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _errorText!,
                                style: const TextStyle(
                                    color: Colors.red, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 18),

                    // Language Dropdown
                    Theme(
                      data: Theme.of(context).copyWith(canvasColor: kDialogBg),
                      child: DropdownButtonFormField<String>(
                        value: selectedLang,
                        menuMaxHeight: 300,
                        onChanged: (value) =>
                            setState(() => selectedLang = value!),
                        decoration: InputDecoration(
                          labelText: "Target Language",
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon: const Icon(Icons.language, color: kText),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: kAccent),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: kAccent, width: 2.0),
                          ),
                        ),
                        items: _languages.map((lang) {
                          return DropdownMenuItem(
                            value: lang,
                            child: Text(lang,
                                style: const TextStyle(color: kText)),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // Upload PDF button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: pickPdf,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kAccent,
                          elevation: 1.5,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          "Choose PDF",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Selected file name or hint
                    Text(
                      fileName != null
                          ? "Selected file: $fileName"
                          : "No file selected",
                      style: TextStyle(
                          color: fileName != null
                              ? kText
                              : Colors.grey,
                          fontSize: 14),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Only .pdf files are supported.",
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

