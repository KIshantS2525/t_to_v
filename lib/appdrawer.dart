import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'intro_page.dart';
import 'main.dart';
import 'downloads_page.dart';
class AppDrawer extends StatelessWidget {
  final VoidCallback onReorderTap;

  const AppDrawer({super.key, required this.onReorderTap});

void _showBugReportDialog(BuildContext context) {
  final TextEditingController _bugController = TextEditingController();

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Rounded edges
      title: const Text(
        "Report a Bug",
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 400, // Minimum width
          maxWidth: 500, // Maximum width for large screens
        ),
        child: TextFormField(
          controller: _bugController,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: "Describe the issue here...",
            border: OutlineInputBorder(),
          ),
        ),
      ),
      actions: [
        TextButton(
          child: const Text("Cancel"),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
          ),
          child: const Text("Send"),
          onPressed: () {
            final bugText = Uri.encodeComponent(_bugController.text);
            final url =
                "mailto:m.p.m.p.t2v@gmail.com?subject=Bug Report&body=$bugText";
            launchUrl(Uri.parse(url));
            Navigator.pop(context);
          },
        ),
      ],
    ),
  );
}


  // void _showAboutDialog(BuildContext context) {
  //   showAboutDialog(
  //     context: context,
  //     applicationName: 'Text-2-Video',
  //     applicationVersion: '1.0.0',
  //     applicationLegalese: '© 2025 Your Team',
  //     children: [
  //       const SizedBox(height: 10),
  //       const Text('An AI tool to convert text into animated videos with additional daily tools.'),
  //     ],
  //   );
//   // }
//   void _showAboutDialog(BuildContext context) {
//   showDialog(
//     context: context,
//     builder: (BuildContext context) {
//       return AlertDialog(
//         backgroundColor: Colors.white,
//         title: const Text(
//           'Text-2-Video',
//           style: TextStyle(
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         content: SingleChildScrollView(
//           child: ListBody(
//             children: const <Widget>[
//           Text('Version 1.0.0'),
// SizedBox(height: 10),
// Text('© 2025 Team Anuvaad'),
// SizedBox(height: 20),
// Text(
//   'An AI-powered tool that transforms text into animated videos, along with smart daily utilities to boost productivity.',
//   textAlign: TextAlign.center,
// ),
//  ],
//           ),
//         ),
//         actions: <Widget>[
//           TextButton(
//             child: const Text('Close'),
//             onPressed: () {
//               Navigator.of(context).pop();
//             },
//           ),
//         ],
//       );
//     },
//   );
// }
void _showAboutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.all(16),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 400, // Increase width here (default is ~280)
          ),
          child: SingleChildScrollView(
            child: ListBody(
              children: const <Widget>[
                Text('Version 1.0.0'),
                SizedBox(height: 10),
                Text('© 2025 Team Anuvaad'),
                SizedBox(height: 20),
                Text(
                  'An AI-powered tool that transforms text into animated videos, along with smart daily utilities to boost productivity.',
                  textAlign: TextAlign.left,
                ),
              ],
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Close'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}


  Future<void> _logout(BuildContext context) async {
    Navigator.of(context).pop(); // Close drawer first

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();

      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.signOut();
        await googleSignIn.disconnect(); // Clear cached account
      }

      await FirebaseAuth.instance.signOut();
    } catch (e) {
      debugPrint('Error during logout: $e');
    }

    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const IntroPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.offWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 120,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.deepNavy,
                    AppColors.softPurple,
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.only(left: 20, bottom: 12),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    'Menu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.reorder, color: Colors.black87),
            title: const Text('Reorder Screen'),
            onTap: () {
              Navigator.of(context).pop();
              onReorderTap(); // callback to trigger reordering
            },
          ),
          ListTile(
            leading: const Icon(Icons.download, color: Colors.black87),
            title: const Text('Downloads'),
            onTap: () {
              Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => DownloadPage()),
);
            },
          ),
          ListTile(
            leading: const Icon(Icons.star_rate, color: Colors.black87),
            title: const Text('Rate Us'),
            onTap: () {
              // _launchUrl("https://play.google.com/store/apps/details?id=com.your.app");
            },
          ),
          ListTile(
            leading: const Icon(Icons.bug_report, color: Colors.black87),
            title: const Text('Feedback'),
            onTap: () {
             _showBugReportDialog(context);
                 },
          ),
          ListTile(
            leading: const Icon(Icons.share, color: Colors.black87),
            title: const Text('Share App'),
            onTap: () {
              Share.share("Check out this app: https://play.google.com/store/apps/details?id=com.your.app");
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Colors.black87),
            title: const Text('About Us'),
            onTap: () => _showAboutDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.black87),
            title: const Text('Logout'),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}
