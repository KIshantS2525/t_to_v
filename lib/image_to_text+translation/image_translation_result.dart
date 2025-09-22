// import 'dart:io';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:http/http.dart' as http;

// const Color kAccent2 = Color(0xFF3F414E);
// const Color kAccent = Color(0xFFFA6E5A);
// const Color kText = Color(0xFF3F414E);

// class ImageTextTranslationResultPage extends StatefulWidget {
//   final File imageFile;
//   final String targetLanguage;

//   const ImageTextTranslationResultPage({
//     Key? key,
//     required this.imageFile,
//     required this.targetLanguage,
//   }) : super(key: key);

//   @override
//   State<ImageTextTranslationResultPage> createState() =>
//       _ImageTextTranslationResultPageState();
// }

// class _ImageTextTranslationResultPageState
//     extends State<ImageTextTranslationResultPage>
//     with SingleTickerProviderStateMixin {
//   String translatedLanguage = "";
//   File? translatedImageFile;
//   bool isLoading = true;
//   String? errorMsg;

//   @override
//   void initState() {
//     super.initState();
//     _processTranslation();
//   }

//   /// ✅ Updated API Integration
// Future<void> _processTranslation() async {
//   setState(() {
//     isLoading = true;
//     errorMsg = null;
//   });

//   try {
//     var uri = Uri.parse("https://jaano-new-hph9enbjbrdjegfb.centralindia-01.azurewebsites.net/snap");

//     print("🔍 Sending request to: $uri");

//     var request = http.MultipartRequest('POST', uri);

//     // Attach image file
//     print("📂 Attaching file: ${widget.imageFile.path}");
//     request.files.add(await http.MultipartFile.fromPath('file', widget.imageFile.path));

//     // Add language
//     print("🌐 Target Language: ${widget.targetLanguage}");
//     request.fields['target_lang'] = widget.targetLanguage;

//     // Optional: Add headers for debugging
//     request.headers.addAll({
//       'Accept': 'application/json',
//     });

//     print("✅ Request Fields: ${request.fields}");
//     print("✅ Headers: ${request.headers}");
//     print("✅ File count: ${request.files.length}");

//     // Send request with timeout
//     var response = await request.send().timeout(const Duration(seconds: 300));
//     var responseBody = await response.stream.bytesToString();

//     print("📡 Response Status Code: ${response.statusCode}");
//     print("📡 Raw Response Body: $responseBody");

//     if (response.statusCode == 200) {
//       try {
//         var data = json.decode(responseBody);

//         print("✅ Parsed JSON: $data");

//         setState(() {
//           translatedLanguage = data['language'] ?? widget.targetLanguage;

//           if (data['translated_image_url'] != null) {
//             print("✅ Translated Image URL: ${data['translated_image_url']}");
//             _downloadImageFromUrl(data['translated_image_url']);
//           } else {
//             print("❌ No translated image URL in response");
//             translatedImageFile = null;
//           }

//           isLoading = false;
//         });
//       } catch (jsonError) {
//         print("❌ JSON Parse Error: $jsonError");
//         setState(() {
//           errorMsg = "Invalid response format from server.";
//           isLoading = false;
//         });
//       }
//     } else {
//       setState(() {
//         errorMsg = "Server error: ${response.statusCode}\n$responseBody";
//         isLoading = false;
//       });
//     }
//   } catch (e) {
//     print("❌ Exception occurred: $e");
//     setState(() {
//       errorMsg = "Failed to process image: $e";
//       isLoading = false;
//     });
//   }
// }


//   /// ✅ Download image from URL and save it temporarily
//   Future<void> _downloadImageFromUrl(String imageUrl) async {
//     try {
//       final response = await http.get(Uri.parse(imageUrl));
//       if (response.statusCode == 200) {
//         final bytes = response.bodyBytes;
//         final tempDir = Directory.systemTemp;
//         final file = File('${tempDir.path}/translated_image.png');
//         await file.writeAsBytes(bytes);
//         setState(() {
//           translatedImageFile = file;
//         });
//       } else {
//         setState(() {
//           translatedImageFile = null;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         translatedImageFile = null;
//       });
//     }
//   }

//   Future<void> _downloadTranslatedImage() async {
//     if (translatedImageFile == null || !translatedImageFile!.existsSync()) return;

//     try {
//       final bytes = await translatedImageFile!.readAsBytes();

//       String? savePath = await FilePicker.platform.saveFile(
//         dialogTitle: 'Save translated image as',
//         fileName: "mpmp_" + translatedImageFile!.path.split(Platform.pathSeparator).last,
//         type: FileType.custom,
//         allowedExtensions: ['jpg', 'jpeg', 'png'],
//         bytes: bytes,
//       );

//       if (savePath != null && savePath.isNotEmpty) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Image saved to: $savePath')),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Save cancelled')),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to download image: ${e.toString()}')),
//       );
//     }
//   }

//   void _showImagePreview(BuildContext context, File img) {
//     showDialog(
//       context: context,
//       builder: (_) => Dialog(
//         backgroundColor: Colors.black.withOpacity(0.92),
//         insetPadding: const EdgeInsets.all(20),
//         child: Stack(
//           children: [
//             InteractiveViewer(
//               child: Image.file(img),
//             ),
//             Positioned(
//               top: 18,
//               left: 16,
//               child: CircleAvatar(
//                 backgroundColor: Colors.black.withOpacity(0.65),
//                 child: IconButton(
//                   icon: const Icon(Icons.arrow_back, color: Colors.white),
//                   onPressed: () => Navigator.of(context).pop(),
//                 ),
//               ),
//             ),
//             Positioned(
//               top: 18,
//               right: 16,
//               child: CircleAvatar(
//                 backgroundColor: Colors.black.withOpacity(0.65),
//                 child: IconButton(
//                   icon: const Icon(Icons.download, color: Colors.white),
//                   onPressed: () async {
//                     await _downloadTranslatedImage();
//                   },
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final String imageName =
//         widget.imageFile.path.split(Platform.pathSeparator).last;

//     return Scaffold(
//       backgroundColor: const Color(0xFFFFF3E3),
//       appBar: AppBar(
//         backgroundColor: kAccent2,
//         foregroundColor: Colors.white,
//         title: const Text("Translation Result"),
//       ),
//       body: Stack(
//         children: [
//           Positioned.fill(child: CustomPaint(painter: ResultSquigglyBgPainter())),
//           Center(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   InkWell(
//                     onTap: () => _showImagePreview(
//                         context, translatedImageFile ?? widget.imageFile),
//                     borderRadius: BorderRadius.circular(12),
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(12),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black12,
//                             blurRadius: 3,
//                             offset: const Offset(0, 1.5),
//                           ),
//                         ],
//                         border: Border.all(color: kAccent.withOpacity(0.08)),
//                       ),
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 16, vertical: 14),
//                       margin: const EdgeInsets.only(bottom: 18),
//                       child: Row(
//                         children: [
//                           const Icon(Icons.image, color: kAccent2),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               imageName,
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.w600,
//                                 color: kText,
//                                 fontSize: 15.5,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Icon(Icons.zoom_in, color: kAccent, size: 22),
//                         ],
//                       ),
//                     ),
//                   ),
//                   Container(
//                     width: 500,
//                     height: 500,
//                     padding: const EdgeInsets.all(24),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(18),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black12,
//                           blurRadius: 12,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: isLoading
//                         ? Center(
//                             child: errorMsg != null
//                                 ? Text(
//                                     errorMsg!,
//                                     style: const TextStyle(
//                                         color: Colors.red, fontSize: 15),
//                                     textAlign: TextAlign.center,
//                                   )
//                                 : const CircularProgressIndicator(
//                                     color: kAccent,
//                                   ),
//                           )
//                         : translatedImageFile != null
//                             ? Column(
//                                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                                 children: [
//                                   Row(
//                                     children: [
//                                       const Icon(Icons.language,
//                                           color: kAccent, size: 20),
//                                       const SizedBox(width: 5),
//                                       Text(
//                                         translatedLanguage,
//                                         style: const TextStyle(
//                                           fontSize: 15,
//                                           fontWeight: FontWeight.w500,
//                                           color: kText,
//                                         ),
//                                       ),
//                                       const Spacer(),
//                                       IconButton(
//                                         tooltip: "Download translated image",
//                                         icon: const Icon(Icons.download,
//                                             color: kAccent, size: 26),
//                                         onPressed: _downloadTranslatedImage,
//                                       ),
//                                     ],
//                                   ),
//                                   const SizedBox(height: 10),
//                                   Expanded(
//                                     child: ClipRRect(
//                                       borderRadius: BorderRadius.circular(9),
//                                       child: InteractiveViewer(
//                                         minScale: 1,
//                                         maxScale: 6,
//                                         child: Image.file(
//                                           translatedImageFile!,
//                                           fit: BoxFit.contain,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               )
//                             : const Center(
//                                 child: Text(
//                                   "Failed to generate translated image.",
//                                   style:
//                                       TextStyle(color: Colors.red, fontSize: 15),
//                                 ),
//                               ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class ResultSquigglyBgPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final gradient = LinearGradient(
//       colors: [Color(0xFFFFC96D), kAccent],
//       begin: Alignment.topLeft,
//       end: Alignment.bottomRight,
//     );
//     final paint1 = Paint()
//       ..shader = gradient.createShader(Rect.fromCircle(
//         center: Offset(size.width * 0.22, size.height * 0.1),
//         radius: size.width * 0.28,
//       ));
//     Path squiggle1 = Path()
//       ..addOval(
//         Rect.fromCircle(
//           center: Offset(size.width * 0.18, size.height * 0.13),
//           radius: size.width * 0.19,
//         ),
//       );
//     canvas.drawPath(squiggle1, paint1);

//     final paint2 = Paint()
//       ..shader = gradient.createShader(
//         Rect.fromCircle(
//           center: Offset(size.width * 0.83, size.height * 0.08),
//           radius: size.width * 0.21,
//         ),
//       );
//     Path squiggle2 = Path();
//     squiggle2.moveTo(size.width * 0.67, size.height * 0.06);
//     squiggle2.cubicTo(
//       size.width * 0.9,
//       size.height * 0.00,
//       size.width * 0.99,
//       size.height * 0.19,
//       size.width * 0.85,
//       size.height * 0.21,
//     );
//     squiggle2.arcToPoint(
//       Offset(size.width * 0.67, size.height * 0.06),
//       radius: Radius.elliptical(size.width * 0.18, size.height * 0.13),
//       clockwise: false,
//     );
//     squiggle2.close();
//     canvas.drawPath(squiggle2, paint2);

//     final paint3 = Paint()
//       ..shader = gradient.createShader(
//         Rect.fromCircle(
//           center: Offset(size.width * 0.18, size.height * 0.82),
//           radius: size.width * 0.33,
//         ),
//       );
//     Path squiggle3 = Path();
//     squiggle3.moveTo(size.width * -0.05, size.height * 0.86);
//     squiggle3.cubicTo(
//       size.width * 0.20,
//       size.height * 0.70,
//       size.width * 0.44,
//       size.height,
//       size.width * 0.18,
//       size.height * 1.05,
//     );
//     squiggle3.arcToPoint(
//       Offset(size.width * -0.05, size.height * 0.86),
//       radius: Radius.elliptical(size.width * 0.38, size.height * 0.47),
//       largeArc: true,
//       clockwise: false,
//     );
//     squiggle3.close();
//     canvas.drawPath(squiggle3, paint3);

//     final paint4 = Paint()
//       ..shader = gradient.createShader(
//         Rect.fromCircle(
//           center: Offset(size.width * 0.82, size.height * 0.97),
//           radius: size.width * 0.13,
//         ),
//       );
//     canvas.drawCircle(
//       Offset(size.width * 0.82, size.height * 0.97),
//       size.width * 0.13,
//       paint4,
//     );
//   }

//   @override
//   bool shouldRepaint(CustomPainter oldDelegate) => false;
// }
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

const Color kAccent2 = Color(0xFF3F414E);
const Color kAccent = Color(0xFFFA6E5A);
const Color kText = Color(0xFF3F414E);

class ImageTextTranslationResultPage extends StatefulWidget {
  final File imageFile;
  final String targetLanguage;

  const ImageTextTranslationResultPage({
    Key? key,
    required this.imageFile,
    required this.targetLanguage,
  }) : super(key: key);

  @override
  State<ImageTextTranslationResultPage> createState() =>
      _ImageTextTranslationResultPageState();
}

class _ImageTextTranslationResultPageState
    extends State<ImageTextTranslationResultPage> {
  String translatedLanguage = "";
  String? translatedImageUrl;
  bool isLoading = true;
  String? errorMsg;

  @override
  void initState() {
    super.initState();
    _processTranslation();
  }

  /// ✅ API Call
  Future<void> _processTranslation() async {
    setState(() {
      isLoading = true;
      errorMsg = null;
    });

    try {
      var uri = Uri.parse(
          "https://jaano-new-hph9enbjbrdjegfb.centralindia-01.azurewebsites.net/snap");

      print("🔍 Sending request to: $uri");

      var request = http.MultipartRequest('POST', uri);

      // Attach image file
      print("📂 Attaching file: ${widget.imageFile.path}");
      request.files.add(
          await http.MultipartFile.fromPath('file', widget.imageFile.path));

      // Add language
      print("🌐 Target Language: ${widget.targetLanguage}");
      request.fields['target_lang'] = widget.targetLanguage;

      print("✅ Request Fields: ${request.fields}");
      print("✅ File count: ${request.files.length}");

      var response =
          await request.send().timeout(const Duration(seconds: 300));
      var responseBody = await response.stream.bytesToString();

      print("📡 Response Status Code: ${response.statusCode}");
      print("📡 Raw Response Body: $responseBody");

      if (response.statusCode == 200) {
        var data = json.decode(responseBody);

        print("✅ Parsed JSON: $data");

        setState(() {
          translatedLanguage = data['language'] ?? widget.targetLanguage;
          translatedImageUrl = data['translated_image_url'];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMsg = "Server error: ${response.statusCode}\n$responseBody";
          isLoading = false;
        });
      }
    } catch (e) {
      print("❌ Exception occurred: $e");
      setState(() {
        errorMsg = "Failed to process image: $e";
        isLoading = false;
      });
    }
  }
Future<void> _downloadImage() async {
  if (translatedImageUrl == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("No translated image to download")),
    );
    return;
  }

  try {
    // ✅ Ask for storage permission dynamically
    final status = await Permission.manageExternalStorage.request();
    final storageStatus = await Permission.storage.request();

    if (!status.isGranted && !storageStatus.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permission denied. Cannot download file.")),
      );
      return;
    }

    // ✅ Download the image from URL
    final response = await http.get(Uri.parse(translatedImageUrl!));
    if (response.statusCode == 200) {
      final bytes = response.bodyBytes;

      // ✅ Save in Downloads folder
      final downloadsDir = Directory('/storage/emulated/0/Download');
      if (!downloadsDir.existsSync()) {
        downloadsDir.createSync(recursive: true);
      }

      final filePath = '${downloadsDir.path}/mpmp_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);

      await file.writeAsBytes(bytes);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Image saved in Downloads: $filePath")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to download image from server")),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Download failed: $e")),
    );
  }
}

  /// ✅ Show Image Preview Dialog
  void _showImagePreview(BuildContext context, String imgUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black.withOpacity(0.92),
        insetPadding: const EdgeInsets.all(20),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.network(imgUrl),
            ),
            Positioned(
              top: 18,
              left: 16,
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.65),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ✅ Download translated image to phone


  @override
  Widget build(BuildContext context) {
    final String imageName =
        widget.imageFile.path.split(Platform.pathSeparator).last;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E3),
      appBar: AppBar(
        backgroundColor: kAccent2,
        foregroundColor: Colors.white,
        title: const Text("Translation Result"),
      ),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: ResultSquigglyBgPainter())),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () {
                      if (translatedImageUrl != null) {
                        _showImagePreview(context, translatedImageUrl!);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 3,
                            offset: const Offset(0, 1.5),
                          ),
                        ],
                        border: Border.all(color: kAccent.withOpacity(0.08)),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      margin: const EdgeInsets.only(bottom: 18),
                      child: Row(
                        children: [
                          const Icon(Icons.image, color: kAccent2),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              imageName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: kText,
                                fontSize: 15.5,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.zoom_in, color: kAccent, size: 22),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 500,
                    height: 500,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: isLoading
                        ? Center(
                            child: errorMsg != null
                                ? Text(
                                    errorMsg!,
                                    style: const TextStyle(
                                        color: Colors.red, fontSize: 15),
                                    textAlign: TextAlign.center,
                                  )
                                : const CircularProgressIndicator(
                                    color: kAccent,
                                  ),
                          )
                        : translatedImageUrl != null
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.language,
                                          color: kAccent, size: 20),
                                      const SizedBox(width: 5),
                                      Text(
                                        translatedLanguage,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                          color: kText,
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        tooltip: "Download Translated Image",
                                        icon: const Icon(Icons.download,
                                            color: kAccent, size: 24),
                                        onPressed: translatedImageUrl != null
                                            ? _downloadImage
                                            : null,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(9),
                                      child: InteractiveViewer(
                                        minScale: 1,
                                        maxScale: 6,
                                        child: Image.network(
                                          translatedImageUrl!,
                                          fit: BoxFit.contain,
                                          loadingBuilder:
                                              (context, child, progress) {
                                            if (progress == null) return child;
                                            return Center(
                                              child:
                                                  CircularProgressIndicator(
                                                value: progress
                                                            .expectedTotalBytes !=
                                                        null
                                                    ? progress
                                                            .cumulativeBytesLoaded /
                                                        progress
                                                            .expectedTotalBytes!
                                                    : null,
                                                color: kAccent,
                                              ),
                                            );
                                          },
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return const Center(
                                              child: Text(
                                                "Failed to load translated image",
                                                style: TextStyle(
                                                    color: Colors.red),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : const Center(
                                child: Text(
                                  "Failed to generate translated image.",
                                  style:
                                      TextStyle(color: Colors.red, fontSize: 15),
                                ),
                              ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ResultSquigglyBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      colors: [Color(0xFFFFC96D), kAccent],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    final paint1 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.22, size.height * 0.1),
        radius: size.width * 0.28,
      ));
    Path squiggle1 = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width * 0.18, size.height * 0.13),
          radius: size.width * 0.19,
        ),
      );
    canvas.drawPath(squiggle1, paint1);

    final paint2 = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.83, size.height * 0.08),
          radius: size.width * 0.21,
        ),
      );
    Path squiggle2 = Path();
    squiggle2.moveTo(size.width * 0.67, size.height * 0.06);
    squiggle2.cubicTo(
      size.width * 0.9,
      size.height * 0.00,
      size.width * 0.99,
      size.height * 0.19,
      size.width * 0.85,
      size.height * 0.21,
    );
    squiggle2.arcToPoint(
      Offset(size.width * 0.67, size.height * 0.06),
      radius: Radius.elliptical(size.width * 0.18, size.height * 0.13),
      clockwise: false,
    );
    squiggle2.close();
    canvas.drawPath(squiggle2, paint2);

    final paint3 = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.18, size.height * 0.82),
          radius: size.width * 0.33,
        ),
      );
    Path squiggle3 = Path();
    squiggle3.moveTo(size.width * -0.05, size.height * 0.86);
    squiggle3.cubicTo(
      size.width * 0.20,
      size.height * 0.70,
      size.width * 0.44,
      size.height,
      size.width * 0.18,
      size.height * 1.05,
    );
    squiggle3.arcToPoint(
      Offset(size.width * -0.05, size.height * 0.86),
      radius: Radius.elliptical(size.width * 0.38, size.height * 0.47),
      largeArc: true,
      clockwise: false,
    );
    squiggle3.close();
    canvas.drawPath(squiggle3, paint3);

    final paint4 = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.82, size.height * 0.97),
          radius: size.width * 0.13,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.97),
      size.width * 0.13,
      paint4,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
