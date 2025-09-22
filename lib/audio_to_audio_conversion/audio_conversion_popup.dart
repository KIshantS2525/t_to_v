import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'audio_conversion_result.dart';

const Color kDialogBg = Color(0xFFF2EDE4);
const Color kAccent = Color(0xFFE9AA5C);
const Color kText = Color(0xFF3F414E);
const Color kMicActive = Color(0xFF7D807A);

class AudioConversionPopup extends StatefulWidget {
  const AudioConversionPopup({Key? key}) : super(key: key);

  @override
  State<AudioConversionPopup> createState() => _AudioConversionPopupState();
}

// ... [Keep imports and constants as-is]

class _AudioConversionPopupState extends State<AudioConversionPopup> {
  final List<String> languages = [
    "English", "Hindi", "Urdu", "Gujarati", "Marathi",
    "Malayalam", "Tamil", "Telugu", "Kannada", "Bengali",
    "Assamese", "Oriya", "Punjabi"
  ];

  String selectedLang = "English";
  String? selectedFileName;
  String? selectedFilePath;
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  bool _isRecording = false;
  String? recordedFilePath;

  // NEW: Error state for inline validation
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _initRecorder();
  }

  Future<void> _initRecorder() async {
    await _recorder.openRecorder();
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedFileName = result.files.single.name;
        selectedFilePath = result.files.single.path!;
        _errorText = null; // Clear error on valid input
      });
    }
  }

  Future<void> _startRecording() async {
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission is required.')),
      );
      return;
    }
    try {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/mpmp_recorded_audio_${DateTime.now().millisecondsSinceEpoch}.aac';
      await _recorder.startRecorder(toFile: path);
      setState(() {
        _isRecording = true;
        recordedFilePath = path;
      });
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  Future<void> _stopRecording() async {
    try {
      await _recorder.stopRecorder();
      setState(() {
        _isRecording = false;
        selectedFileName = "Recorded Clip.aac";
        selectedFilePath = recordedFilePath;
        _errorText = null; // Clear error on valid record
      });
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  void _cancelSelection() {
    setState(() {
      selectedFileName = null;
      selectedFilePath = null;
      recordedFilePath = null;
    });
  }

  void _submit() {
    if (selectedFilePath != null) {
      setState(() => _errorText = null);
      Navigator.of(context).pop();
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (context) => AudioConversionResultPage(
            fileName: selectedFileName!,
            language: selectedLang,
            filePath: selectedFilePath!,
          ),
        ),
      );
    } else {
      setState(() {
        _errorText = "Please select or record an audio file.";
      });
    }
  }

  @override
  void dispose() {
    _recorder.closeRecorder();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: kDialogBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                icon: const Icon(Icons.close, color: kAccent),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onLongPressStart: (_) => _startRecording(),
              onLongPressEnd: (_) => _stopRecording(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (_isRecording ? kMicActive : kAccent).withOpacity(0.13),
                ),
                child: Icon(
                  Icons.mic,
                  size: 68,
                  color: _isRecording ? kMicActive : kAccent,
                ),
              ),
            ),
            Text(
              _isRecording ? "Recording..." : "Hold to record",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                color: _isRecording ? kMicActive : kText,
              ),
            ),
            const SizedBox(height: 16),
            Theme(
              data: Theme.of(context).copyWith(
                canvasColor: kDialogBg,
              ),
              child: DropdownButtonFormField<String>(
                value: selectedLang,
                menuMaxHeight: 300,
                onChanged: (value) => setState(() => selectedLang = value!),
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
                    borderSide: const BorderSide(color: kAccent, width: 2.0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: languages.map((lang) {
                  return DropdownMenuItem(
                    value: lang,
                    child: Text(lang, style: const TextStyle(color: kText)),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            /// Upload area
            if (selectedFileName == null)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12),
                margin: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: kAccent, width: 1.3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.upload_file, color: kAccent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextButton(
                        onPressed: _pickAudio,
                        child: const Text("Upload audio file", style: TextStyle(color: kText)),
                      ),
                    ),
                  ],
                ),
              ),
            if (selectedFileName != null)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                margin: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: kAccent.withOpacity(0.4)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.audiotrack, color: kAccent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        selectedFileName!,
                        style: const TextStyle(color: kText, fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: _cancelSelection,
                    )
                  ],
                ),
              ),

            /// 🔴 Error message below file section
            if (_errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _errorText!,
                        style: const TextStyle(color: Colors.red, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text("Submit", style: TextStyle(color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
