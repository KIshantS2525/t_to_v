// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:open_file/open_file.dart';

// class DownloadPage extends StatefulWidget {
//   const DownloadPage({Key? key}) : super(key: key);

//   @override
//   State<DownloadPage> createState() => _DownloadPageState();
// }

// class _DownloadPageState extends State<DownloadPage> {
//   List<FileSystemEntity> downloadedFiles = [];

//   @override
//   void initState() {
//     super.initState();
//     fetchDownloads();
//   }

//   Future<void> fetchDownloads() async {
//    final dir = Directory('/storage/emulated/0/Download'); // Safe to access
// // Root of internal storage

// if (!await dir.exists()) return;

// final allFiles = <FileSystemEntity>[];

// await for (final entity in dir.list(recursive: true, followLinks: false)) {
//   if (entity is File && entity.path.toLowerCase().contains('mpmp_')) {
//     allFiles.add(entity);
//   }
// }
//     final mpmpFiles = allFiles.where((file) =>
//         file is File && file.path.toLowerCase().contains('mpmp_')).toList();

//     setState(() {
//       downloadedFiles = mpmpFiles;
//     });
//   }

//   Icon _getIcon(String path) {
//     final extension = path.split('.').last.toLowerCase();
//     if (['jpg', 'jpeg', 'png', 'gif'].contains(extension)) {
//       return const Icon(Icons.image, color: Colors.black87);
//     } else if (['mp4', 'mkv', 'avi'].contains(extension)) {
//       return const Icon(Icons.video_file, color: Colors.black87);
//     } else if (['pdf'].contains(extension)) {
//       return const Icon(Icons.picture_as_pdf, color: Colors.black87);
//     } else if (['txt'].contains(extension)) {
//       return const Icon(Icons.description, color: Colors.black87);
//     } else {
//       return const Icon(Icons.insert_drive_file, color: Colors.black87);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text("Downloads", style: TextStyle(color: Colors.black)),
//         backgroundColor: Colors.white,
//         iconTheme: const IconThemeData(color: Colors.black),
//         elevation: 0,
//       ),
//       body: downloadedFiles.isEmpty
//           ? const Center(child: Text("No downloads found."))
//           : ListView.builder(
//               itemCount: downloadedFiles.length,
//               itemBuilder: (context, index) {
//                 final file = downloadedFiles[index];
//                 final fileName = file.path.split('/').last;

//                 return ListTile(
//                   leading: _getIcon(file.path),
//                   title: Text(fileName),
//                   onTap: () => OpenFile.open(file.path),
//                 );
//               },
//             ),
//     );
//   }
// }


import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';

class DownloadPage extends StatefulWidget {
  const DownloadPage({Key? key}) : super(key: key);

  @override
  State<DownloadPage> createState() => _DownloadPageState();
}

class _DownloadPageState extends State<DownloadPage> {
  List<FileSystemEntity> downloadedFiles = [];

  @override
  void initState() {
    super.initState();
    requestPermissionAndFetch();
  }

 Future<void> requestPermissionAndFetch() async {
  if (Platform.isAndroid && await Permission.manageExternalStorage.isDenied) {
    final status = await Permission.manageExternalStorage.request();

    if (!status.isGranted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Permission Required"),
          content: const Text(
              "To view your downloads, allow file access in app settings."),
          actions: [
            TextButton(
              child: const Text("Open Settings"),
              onPressed: () {
                openAppSettings();
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      );
      return;
    }
  }

  fetchDownloads();
}


  Future<void> fetchDownloads() async {
    try {
      final dir = Directory('/storage/emulated/0/Download'); // Download folder
      if (!await dir.exists()) return;

      final List<FileSystemEntity> mpmpFiles = [];
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File && entity.path.toLowerCase().contains('mpmp_')) {
          mpmpFiles.add(entity);
        }
      }

      setState(() {
        downloadedFiles = mpmpFiles;
      });
    } catch (e) {
      print("Error fetching files: $e");
    }
  }

  Icon _getIcon(String path) {
    final extension = path.split('.').last.toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif'].contains(extension)) {
      return const Icon(Icons.image, color: Colors.black87);
    } else if (['mp4', 'mkv', 'avi'].contains(extension)) {
      return const Icon(Icons.video_file, color: Colors.black87);
    } else if (['pdf'].contains(extension)) {
      return const Icon(Icons.picture_as_pdf, color: Colors.black87);
    } else if (['txt'].contains(extension)) {
      return const Icon(Icons.description, color: Colors.black87);
    } else {
      return const Icon(Icons.insert_drive_file, color: Colors.black87);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Downloads", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      body: downloadedFiles.isEmpty
          ? const Center(child: Text("No downloads found."))
          : ListView.builder(
              itemCount: downloadedFiles.length,
              itemBuilder: (context, index) {
                final file = downloadedFiles[index];
                final fileName = file.path.split('/').last;

                return ListTile(
                  leading: _getIcon(file.path),
                  title: Text(fileName),
                  onTap: () => OpenFile.open(file.path),
                );
              },
            ),
    );
  }
}
