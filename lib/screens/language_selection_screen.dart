import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'dart:ui';
import 'package:app_demo/screens/home_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:app_demo/l10n/app_localizations.dart';

class LanguageSelectionScreen extends StatefulWidget {
  final Locale initialLocale;
  final bool isFirstRun;
  final Function(Locale) onLocaleSelected;

  const LanguageSelectionScreen({
    Key? key,
    required this.initialLocale,
    required this.isFirstRun,
    required this.onLocaleSelected,
  }) : super(key: key);

  @override
  _LanguageSelectionScreenState createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String? _selectedLanguage;
  TextDirection _currentDirection = TextDirection.ltr;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.initialLocale.languageCode;
    _currentDirection = (_selectedLanguage == 'ur' || _selectedLanguage == 'ar')
        ? TextDirection.rtl
        : TextDirection.ltr;
  }

  // Future<void> _onLanguageSelected(
  //     BuildContext context, String langCode) async {
  //   setState(() {
  //     _selectedLanguage = langCode;

  //     //  First update direction for ALL tiles
  //     if (langCode == 'ur' || langCode == 'ar') {
  //       _currentDirection = TextDirection.rtl;
  //     } else {
  //       _currentDirection = TextDirection.ltr;
  //     }
  //   });

  //   //  Delay to let UI update before navigating
  //   Future.delayed(const Duration(milliseconds: 300), () {
  //     _saveLanguageAndGoHome(context, langCode);
  //   });
  // }

  Future<void> _onLanguageSelected(
      BuildContext context, String langCode) async {
    setState(() {
      _selectedLanguage = langCode;
      _currentDirection = (langCode == 'ur' || langCode == 'ar')
          ? TextDirection.rtl
          : TextDirection.ltr;
    });

    // If first run → apply immediately
    if (widget.isFirstRun) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _saveLanguageAndGoHome(context, langCode);
      });
    }
  }

  Future<void> _saveLanguageAndGoHome(
      BuildContext context, String langCode) async {
    // Save Selection
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString('selectedLanguage', langCode);

    // update language in app state

    final locale = Locale(langCode);
    widget.onLocaleSelected(locale);

    // Naviagte directly to homeScreen

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          initialLocale: locale,
          onLocaleChanged: widget.onLocaleSelected,
          isFirstRun: false,
        ),
      ),
    );
  }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Select Language")),
//       body: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.blue, width: 2),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Stack(
//               children: [
//                 RadioListTile<String>(
//                   value: 'en',
//                   groupValue: _selectedLanguage,
//                   onChanged: (value) {
//                     setState(() => _selectedLanguage = value);
//                     _saveLanguageAndGoHome(context, value!);
//                   },
//                   title: const SizedBox(),
//                   // title: const Center(child: Text("English")),
//                   controlAffinity: ListTileControlAffinity.trailing,
//                 ),
//                 const Positioned(
//                   left: 90,
//                   top: 15,
//                   child: Text("English", style: TextStyle(fontSize: 18)),
//                 ),
//               ],
//             ),
//           ),
//           Container(
//             margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.blue, width: 2),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Stack(
//               children: [
//                 RadioListTile<String>(
//                   value: 'ur',
//                   groupValue: _selectedLanguage,
//                   onChanged: (value) {
//                     setState(() => _selectedLanguage = value);
//                     _saveLanguageAndGoHome(context, value!);
//                   },
//                   title: const SizedBox(),
//                   controlAffinity: ListTileControlAffinity.trailing,
//                 ),
//                 const Positioned(
//                   left: 90,
//                   top: 15,
//                   child: Text("اردو", style: TextStyle(fontSize: 18)),
//                 ),
//               ],
//             ),
//           ),
//           Container(
//             margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.blue, width: 2),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Stack(
//               children: [
//                 RadioListTile<String>(
//                   value: 'ar',
//                   groupValue: _selectedLanguage,
//                   onChanged: (value) {
//                     setState(() => _selectedLanguage = value);
//                     _saveLanguageAndGoHome(context, value!);
//                   },
//                   title: const SizedBox(),
//                   controlAffinity: ListTileControlAffinity.trailing,
//                 ),
//                 const Positioned(
//                   left: 90,
//                   top: 15,
//                   child: Text("العربية", style: TextStyle(fontSize: 18)),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).selectLanguage),
      ),
      body: Directionality(
        textDirection: _currentDirection,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLanguageTile(value: 'en', label: "English"),
            _buildLanguageTile(value: 'ar', label: "العربية"),
            _buildLanguageTile(value: 'ur', label: "اردو"),
            // Show button only when NOT first run
            if (!widget.isFirstRun)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    if (_selectedLanguage != null) {
                      _saveLanguageAndGoHome(context, _selectedLanguage!);
                    }
                  },
                  child: Text(AppLocalizations.of(context).confirm),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageTile({required String value, required String label}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(
          color: _selectedLanguage == value ? Colors.black : Colors.blue,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: RadioListTile<String>(
        value: value,
        groupValue: _selectedLanguage,
        onChanged: (val) => _onLanguageSelected(context, val!),
        controlAffinity: _selectedLanguage == "en"
            ? ListTileControlAffinity.leading
            : ListTileControlAffinity.trailing,
        title: GestureDetector(
          onTap: () => _onLanguageSelected(context, value),
          child: Text(label, style: const TextStyle(fontSize: 18)),
        ),
      ),
    );
  }
}
