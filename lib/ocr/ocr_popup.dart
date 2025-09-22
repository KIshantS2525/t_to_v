import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'ocr_result.dart';

const Color kOcrDialogBg = Color(0xFFF2EDE4);
const Color kOcrAccent = Color(0xFFFC9D65);
const Color kOcrText = Color(0xFF3F414E);

class OcrPopup extends StatefulWidget {
  const OcrPopup({Key? key}) : super(key: key);

  @override
  State<OcrPopup> createState() => _OcrPopupState();
}

// class _OcrPopupState extends State<OcrPopup> {
//   File? _selectedImage;
//   String? _errorText; // ✅ Error handling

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
//           _errorText = null; // ✅ Clear existing errors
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
//         _errorText = "Please select an image to continue."; // ✅ Set error text
//       });
//       return;
//     }

//     setState(() {
//       _errorText = null;
//     });

//    Navigator.of(context).pop();
// Navigator.of(context, rootNavigator: true).push(
//   MaterialPageRoute(
//     builder: (context) => OcrResultPage(
//       imageFile: _selectedImage!,
//       selectedLanguage: _selectedLanguage, // <-- pass your language variable here
//     ),
//   ),
// );

//   Widget _buildPreviewBox(BuildContext context) {
//     if (_selectedImage == null) {
//       return Container(
//         height: 180,
//         width: double.infinity,
//         margin: const EdgeInsets.only(top: 22),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           border: Border.all(color: kOcrAccent.withOpacity(0.13), width: 1.2),
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Center(
//           child: Padding(
//             padding: const EdgeInsets.all(14.0),
//             child: Image.asset(
//               'assets/01.png',
//               width: 200,
//               height: 200,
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
//             margin: const EdgeInsets.only(top: 22),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               border: Border.all(color: kOcrAccent.withOpacity(0.42)),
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
//                 color: kOcrDialogBg,
//                 borderRadius: BorderRadius.circular(22),
//                 boxShadow: [
//                   BoxShadow(
//                       color: Colors.black.withOpacity(0.060),
//                       blurRadius: 15,
//                       offset: const Offset(0, 4))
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
//                           icon: const Icon(Icons.close, color: kOcrAccent),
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
//                         color: kOcrText,
//                         letterSpacing: 0.1,
//                       ),
//                     ),

//                     /// Preview/Upload box
//                     _buildPreviewBox(context),

//                     /// 🔴 Inline Error Message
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
//                             icon: const Icon(Icons.folder_open, color: kOcrAccent),
//                             label: const Text(
//                               "From device",
//                               style: TextStyle(fontWeight: FontWeight.w500, color: kOcrText),
//                             ),
//                             onPressed: () => _pickImage(ImageSource.gallery),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.white,
//                               foregroundColor: kOcrAccent,
//                               elevation: 0,
//                               side: BorderSide(color: kOcrAccent.withOpacity(0.14), width: 1.3),
//                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                               padding: const EdgeInsets.symmetric(vertical: 14),
//                               textStyle: const TextStyle(fontSize: 15),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 15),
//                         Expanded(
//                           child: ElevatedButton.icon(
//                             icon: const Icon(Icons.photo_camera_outlined, color: kOcrAccent),
//                             label: const Text(
//                               "Camera",
//                               style: TextStyle(fontWeight: FontWeight.w500, color: kOcrText),
//                             ),
//                             onPressed: () => _pickImage(ImageSource.camera),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.white,
//                               foregroundColor: kOcrAccent,
//                               elevation: 0,
//                               side: BorderSide(color: kOcrAccent.withOpacity(0.14), width: 1.3),
//                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                               padding: const EdgeInsets.symmetric(vertical: 14),
//                               textStyle: const TextStyle(fontSize: 15),
//                             ),
//                           ),
//                         )
//                       ],
//                     ),
//                     const SizedBox(height: 29),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: _submit,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: kOcrAccent,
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
class _OcrPopupState extends State<OcrPopup> {
  File? _selectedImage;
  String? _errorText;

  // ✅ Added language selection variable with default
  String _selectedLanguage = 'English';

  final List<String> _languages = [
      "English",
  "Hindi",
  "Urdu",
  "Gujarati",
  "Marathi",
  "Malayalam",
  "Tamil",
  "Telugu",
  "Kannada",
  "Bengali",
  "Assamese",
  "Oriya",
  "Punjabi",
  "Bhojpuri"
  ];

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
        _errorText = "Please select an image to continue.";
      });
      return;
    }

    setState(() {
      _errorText = null;
    });

    Navigator.of(context).pop();
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (context) => OcrResultPage(
          imageFile: _selectedImage!,
          selectedLanguage: _selectedLanguage, // ✅ Now defined
        ),
      ),
    );
  }

  Widget _buildPreviewBox(BuildContext context) {
    if (_selectedImage == null) {
      return Container(
        height: 180,
        width: double.infinity,
        margin: const EdgeInsets.only(top: 22),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: kOcrAccent.withOpacity(0.13), width: 1.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Image.asset(
              'assets/01.png',
              width: 200,
              height: 200,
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
            margin: const EdgeInsets.only(top: 22),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: kOcrAccent.withOpacity(0.42)),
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
                color: kOcrDialogBg,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.060),
                      blurRadius: 15,
                      offset: const Offset(0, 4))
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
                          icon: const Icon(Icons.close, color: kOcrAccent),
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
                        color: kOcrText,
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

                    // ✅ Added language dropdown
                    // DropdownButtonFormField<String>(
                    //   value: _selectedLanguage,
                    //   menuMaxHeight: 300,
                    //   decoration: const InputDecoration(
                    //     labelText: 'Select Language',
                    //     border: OutlineInputBorder(),
                    //   ),
                    //   onChanged: (value) {
                    //     setState(() {
                    //       _selectedLanguage = value!;
                    //     });
                    //   },
                    //   items: _languages
                    //       .map((lang) => DropdownMenuItem(
                    //             value: lang,
                    //             child: Text(lang),
                    //           ))
                    //       .toList(),
                    // ),

                    // const SizedBox(height: 18),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.folder_open, color: kOcrAccent),
                            label: const Text(
                              "From device",
                              style: TextStyle(fontWeight: FontWeight.w500, color: kOcrText),
                            ),
                            onPressed: () => _pickImage(ImageSource.gallery),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: kOcrAccent,
                              elevation: 0,
                              side: BorderSide(color: kOcrAccent.withOpacity(0.14), width: 1.3),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              textStyle: const TextStyle(fontSize: 15),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.photo_camera_outlined, color: kOcrAccent),
                            label: const Text(
                              "Camera",
                              style: TextStyle(fontWeight: FontWeight.w500, color: kOcrText),
                            ),
                            onPressed: () => _pickImage(ImageSource.camera),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: kOcrAccent,
                              elevation: 0,
                              side: BorderSide(color: kOcrAccent.withOpacity(0.14), width: 1.3),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              textStyle: const TextStyle(fontSize: 15),
                            ),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 29),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kOcrAccent,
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
