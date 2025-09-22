// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';
// import 'package:permission_handler/permission_handler.dart';

// import 'image_translation_result.dart';

// // Colors for this card/popup
// const Color kDialogBg = Color(0xFFF2EDE4);
// const Color kAccent = Color(0xFFFA6E5A); // Submit button color
// const Color kText = Color(0xFF3F414E);

// final List<String> languages = [
//   "English", "Hindi", "Urdu", "Gujarati", "Marathi",
//   "Malayalam", "Tamil", "Telugu", "Kannada", "Bengali",
//   "Assamese", "Oriya", "Punjabi"
// ];


// class ImageToTextTranslationPopup extends StatefulWidget {
//   const ImageToTextTranslationPopup({Key? key}) : super(key: key);

//   @override
//   State<ImageToTextTranslationPopup> createState() =>
//       _ImageToTextTranslationPopupState();
// }

// class _ImageToTextTranslationPopupState
//     extends State<ImageToTextTranslationPopup> {
//   File? _selectedImage;
//   String selectedLangDisplay = languages.first;
//   String? _errorText;

//   Future<void> _pickImage(ImageSource source) async {
//     if (source == ImageSource.camera) {
//       final status = await Permission.camera.request();
//       if (!status.isGranted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Camera permission is required.")),
//         );
//         return;
//       }
//     }

//     final picker = ImagePicker();
//     final XFile? pickedFile = await picker.pickImage(
//       source: source,
//       imageQuality: 85,
//       preferredCameraDevice: CameraDevice.rear,
//     );

//     if (pickedFile != null) {
//       final file = File(pickedFile.path);
//       final ext = file.path.split(".").last.toLowerCase();
//       if (["jpg", "jpeg", "png"].contains(ext)) {
//         setState(() {
//           _selectedImage = file;
//           _errorText = null;
//         });
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Only JPG, JPEG, PNG files are allowed.")),
//         );
//       }
//     }
//   }

//   void _submit() {
//     if (_selectedImage == null) {
//       setState(() {
//         _errorText = "Please select an image.";
//       });
//       return;
//     }
//     setState(() => _errorText = null);

//     // Pass image and language code to the next page
//     Navigator.of(context).pop();
//     Navigator.of(context, rootNavigator: true).push(
//       MaterialPageRoute(
//         builder: (context) => ImageTextTranslationResultPage(
//           imageFile: _selectedImage!,
//           targetLanguage: selectedLangDisplay!,

//         ),
//       ),
//     );
//   }

//   Widget _buildPreviewBox(BuildContext context) {
//     if (_selectedImage == null) {
//       return Container(
//         height: 180,
//         width: double.infinity,
//         margin: const EdgeInsets.symmetric(vertical: 22),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           border: Border.all(color: kAccent.withOpacity(0.13), width: 1.2),
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Center(
//           child: Padding(
//             padding: const EdgeInsets.all(14.0),
//             child: Image.asset(
//               'assets/01.png',
//               width: 250,
//               height: 250,
//               fit: BoxFit.contain,
//               color: Colors.black.withOpacity(0.15),
//               colorBlendMode: BlendMode.srcATop,
//             ),
//           ),
//         ),
//       );
//     } else {
//       return Stack(
//         children: [
//           Container(
//             height: 180,
//             width: double.infinity,
//             margin: const EdgeInsets.symmetric(vertical: 22),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               border: Border.all(color: kAccent.withOpacity(0.42)),
//               borderRadius: BorderRadius.circular(16),
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(14),
//               child: Image.file(
//                 _selectedImage!,
//                 width: double.infinity,
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),
//           Positioned(
//             top: 10,
//             right: 10,
//             child: Material(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(22),
//               child: InkWell(
//                 borderRadius: BorderRadius.circular(22),
//                 onTap: () => setState(() => _selectedImage = null),
//                 child: const Padding(
//                   padding: EdgeInsets.all(3.5),
//                   child: Icon(Icons.close, color: Colors.red, size: 22),
//                 ),
//               ),
//             ),
//           )
//         ],
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 38),
//       child: Container(
//         padding: EdgeInsets.zero,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(18),
//           color: Colors.transparent,
//           boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 18)],
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               decoration: BoxDecoration(
//                 color: kDialogBg,
//                 borderRadius: BorderRadius.circular(22),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.060),
//                     blurRadius: 15,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 18.0),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Align(
//                       alignment: Alignment.topLeft,
//                       child: Container(
//                         decoration: const BoxDecoration(
//                           color: Colors.white,
//                           shape: BoxShape.circle,
//                         ),
//                         child: IconButton(
//                           icon: const Icon(Icons.close, color: kAccent),
//                           onPressed: () => Navigator.of(context).pop(),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 7),
//                     const Text(
//                       "Upload Image",
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: kText,
//                         letterSpacing: 0.1,
//                       ),
//                     ),
//                     _buildPreviewBox(context),

//                     /// Inline Error Message
//                     if (_errorText != null)
//                       Padding(
//                         padding: const EdgeInsets.only(top: 6.0, left: 4.0),
//                         child: Row(
//                           children: [
//                             const Icon(Icons.error_outline, color: Colors.red, size: 18),
//                             const SizedBox(width: 6),
//                             Flexible(
//                               child: Text(
//                                 _errorText!,
//                                 style: const TextStyle(color: Colors.red, fontSize: 14),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),

//                     const SizedBox(height: 18),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: ElevatedButton.icon(
//                             icon: const Icon(Icons.folder_open, color: kAccent),
//                             label: const Text(
//                               "From device",
//                               style: TextStyle(fontWeight: FontWeight.w500, color: kText),
//                             ),
//                             onPressed: () => _pickImage(ImageSource.gallery),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.white,
//                               foregroundColor: kAccent,
//                               elevation: 0,
//                               side: BorderSide(color: kAccent.withOpacity(0.14), width: 1.3),
//                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                               padding: const EdgeInsets.symmetric(vertical: 14),
//                               textStyle: const TextStyle(fontSize: 15),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 15),
//                         Expanded(
//                           child: ElevatedButton.icon(
//                             icon: const Icon(Icons.photo_camera_outlined, color: kAccent),
//                             label: const Text(
//                               "Camera",
//                               style: TextStyle(fontWeight: FontWeight.w500, color: kText),
//                             ),
//                             onPressed: () => _pickImage(ImageSource.camera),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.white,
//                               foregroundColor: kAccent,
//                               elevation: 0,
//                               side: BorderSide(color: kAccent.withOpacity(0.14), width: 1.3),
//                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                               padding: const EdgeInsets.symmetric(vertical: 14),
//                               textStyle: const TextStyle(fontSize: 15),
//                             ),
//                           ),
//                         )
//                       ],
//                     ),
//                     const SizedBox(height: 18),
//                     Theme(
//                       data: Theme.of(context).copyWith(canvasColor: kDialogBg),
//                       child: DropdownButtonFormField<String>(
//   value: selectedLangDisplay,
//   menuMaxHeight: 300,
//   onChanged: (value) => setState(() => selectedLangDisplay = value!),
//   decoration: InputDecoration(
//     labelText: "Target Language",
//     filled: true,
//     fillColor: Colors.white,
//     prefixIcon: const Icon(Icons.language, color: kText),
//     enabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: const BorderSide(color: kAccent),
//     ),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: const BorderSide(color: kAccent, width: 2.0),
//     ),
//   ),
//   items: languages.map((lang) {
//     return DropdownMenuItem(
//       value: lang,
//       child: Text(lang, style: const TextStyle(color: kText)),
//     );
//   }).toList(),
// ),

//                     ),
//                     const SizedBox(height: 25),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: _submit,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: kAccent,
//                           elevation: 1.5,
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                         ),
//                         child: const Text(
//                           "Submit",
//                           style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // Don't forget: update `ImageTextTranslationResultPage`'s constructor to accept imageFile and targetLanguageCode.
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

import 'image_translation_result.dart';

// Colors for this card/popup
const Color kDialogBg = Color(0xFFF2EDE4);
const Color kAccent = Color(0xFFFA6E5A); // Submit button color
const Color kText = Color(0xFF3F414E);

// Language options
final List<String> languages = [
  "English", "Hindi", "Urdu", "Gujarati", "Marathi",
  "Malayalam", "Tamil", "Telugu", "Kannada", "Bengali",
  "Assamese", "Oriya", "Punjabi"
];

class ImageToTextTranslationPopup extends StatefulWidget {
  const ImageToTextTranslationPopup({Key? key}) : super(key: key);

  @override
  State<ImageToTextTranslationPopup> createState() =>
      _ImageToTextTranslationPopupState();
}

class _ImageToTextTranslationPopupState
    extends State<ImageToTextTranslationPopup> {
  File? _selectedImage;
  String selectedLangDisplay = languages.first;
  String? _errorText;

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Camera permission is required.")),
        );
        return;
      }
    }

    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.rear,
    );

    if (pickedFile != null) {
      final file = File(pickedFile.path);
      final ext = file.path.split(".").last.toLowerCase();
      if (["jpg", "jpeg", "png"].contains(ext)) {
        setState(() {
          _selectedImage = file;
          _errorText = null;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Only JPG, JPEG, PNG files are allowed.")),
        );
      }
    }
  }

  void _submit() {
    if (_selectedImage == null) {
      setState(() {
        _errorText = "Please select an image.";
      });
      return;
    }
    setState(() => _errorText = null);

    // Pass image and language to the next page
    Navigator.of(context).pop();
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (context) => ImageTextTranslationResultPage(
          imageFile: _selectedImage!,
          targetLanguage: selectedLangDisplay,
        ),
      ),
    );
  }

  Widget _buildPreviewBox(BuildContext context) {
    if (_selectedImage == null) {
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
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Image.asset(
              'assets/01.png',
              width: 250,
              height: 250,
              fit: BoxFit.contain,
              color: Colors.black.withOpacity(0.15),
              colorBlendMode: BlendMode.srcATop,
            ),
          ),
        ),
      );
    } else {
      return Stack(
        children: [
          Container(
            height: 180,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 22),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: kAccent.withOpacity(0.42)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                _selectedImage!,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => setState(() => _selectedImage = null),
                child: const Padding(
                  padding: EdgeInsets.all(3.5),
                  child: Icon(Icons.close, color: Colors.red, size: 22),
                ),
              ),
            ),
          )
        ],
      );
    }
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
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 18)],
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
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 18.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.close, color: kAccent),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      "Upload Image",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: kText,
                        letterSpacing: 0.1,
                      ),
                    ),
                    _buildPreviewBox(context),

                    if (_errorText != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6.0, left: 4.0),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 18),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _errorText!,
                                style: const TextStyle(color: Colors.red, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.folder_open, color: kAccent),
                            label: const Text(
                              "From device",
                              style: TextStyle(fontWeight: FontWeight.w500, color: kText),
                            ),
                            onPressed: () => _pickImage(ImageSource.gallery),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: kAccent,
                              elevation: 0,
                              side: BorderSide(color: kAccent.withOpacity(0.14), width: 1.3),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              textStyle: const TextStyle(fontSize: 15),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.photo_camera_outlined, color: kAccent),
                            label: const Text(
                              "Camera",
                              style: TextStyle(fontWeight: FontWeight.w500, color: kText),
                            ),
                            onPressed: () => _pickImage(ImageSource.camera),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: kAccent,
                              elevation: 0,
                              side: BorderSide(color: kAccent.withOpacity(0.14), width: 1.3),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              textStyle: const TextStyle(fontSize: 15),
                            ),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 18),
                    Theme(
                      data: Theme.of(context).copyWith(canvasColor: kDialogBg),
                      child: DropdownButtonFormField<String>(
  value: languages.contains(selectedLangDisplay) ? selectedLangDisplay : languages.first,
  menuMaxHeight: 300,
  onChanged: (value) => setState(() => selectedLangDisplay = value!),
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
      borderSide: const BorderSide(color: kAccent, width: 2.0),
    ),
  ),
  items: languages.map((lang) {
    return DropdownMenuItem(
      value: lang,
      child: Text(lang, style: const TextStyle(color: kText)),
    );
  }).toList(),
)

                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kAccent,
                          elevation: 1.5,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          "Submit",
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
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
