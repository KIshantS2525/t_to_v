import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import 'doc_summarizer_result.dart';

// Styling
const Color kDialogBg = Color(0xFFF2EDE4);
const Color kAccent = Color(0xFF8E97FD);
const Color kText = Color(0xFF3F414E);
const Color kOffWhite = Color(0xFFF8F6F0); // off-white for dropdown

class DocSummariserPopup extends StatefulWidget {
  const DocSummariserPopup({Key? key}) : super(key: key);

  @override
  State<DocSummariserPopup> createState() => _DocSummariserPopupState();
}

class _DocSummariserPopupState extends State<DocSummariserPopup> {
  String? fileName;
  String selectedLang = "English";

  final List<String> _languages = [
    "English", "Hindi", "Urdu", "Gujarati", "Marathi", "Malayalam",
    "Tamil", "Telugu", "Kannada", "Bengali", "Assamese", "Oriya", "Punjabi", "Bhojpuri"
  ];

  Future<void> pickPdf() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.extension == 'pdf') {
        setState(() => fileName = result.files.single.name);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Selected: $fileName')),
        );

        Navigator.of(context).pop();
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder: (context) => DocSummaryResultPage(
              fileName: result.files.single.name,
              filePath: result.files.single.path!,
              selectedLang: selectedLang, // Pass to result page if you wish
            ),
          ),
        );

      } else if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Only PDF files are allowed.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking file: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: kDialogBg,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 22,
              ),
            ],
          ),
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Close Button
                Align(
                  alignment: Alignment.topLeft,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, color: kAccent, size: 18),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Upload PDF Document",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kText,
                  ),
                ),
                const SizedBox(height: 20),
                // Language Dropdown
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: kOffWhite,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedLang,
                        borderRadius: BorderRadius.circular(12),
                        icon: const Icon(Icons.arrow_drop_down, color: kAccent),
                        dropdownColor: kOffWhite,
                        style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w500),
                        onChanged: (String? newVal) {
                          setState(() {
                            if (newVal != null) selectedLang = newVal;
                          });
                        },
                        items: _languages.map((lang) {
                          return DropdownMenuItem(
                            value: lang,
                            child: Text(lang),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: pickPdf,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Choose PDF'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: kAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 14.0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                if (fileName != null)
                  Text(
                    "Selected file: $fileName",
                    style: const TextStyle(color: kText),
                  )
                else
                  const Text(
                    "No file selected",
                    style: TextStyle(color: Colors.grey),
                  ),
                const SizedBox(height: 12),
                const Text(
                  "Only .pdf files are supported.",
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
