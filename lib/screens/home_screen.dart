import 'package:flutter/material.dart';
import 'dart:ffi';
import 'dart:collection';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import 'package:reorderable_grid_view/reorderable_grid_view.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_render/pdf_render.dart' as pdf_render;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'create_pdf_screen.dart';
import 'package:app_demo/l10n/app_localizations.dart';
import 'pdf_view_screen.dart';
import 'language_selection_screen.dart';
import 'package:app_demo/screens/pdf_preview_widget.dart';
import 'pdf_preview_widget.dart';

class HomeScreen extends StatefulWidget {
  final Locale initialLocale;
  final void Function(Locale)? onLocaleChanged;
  final bool isFirstRun;

  const HomeScreen({
    Key? key,
    required this.initialLocale,
    required this.onLocaleChanged,
    this.isFirstRun = false, // default so older calls still work
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class RecentFile {
  final File file;
  final DateTime convertedTime;

  RecentFile({
    required this.file,
    required this.convertedTime,
  });

  Map<String, dynamic> toJson() => {
        'path': file.path,
        'convertedTime': convertedTime.toIso8601String(),
      };

  static RecentFile fromJson(Map<String, dynamic> json) => RecentFile(
        file: File(json['path']),
        convertedTime: DateTime.parse(json['convertedTime']),
      );
}

class MergeOption {
  final int index1;
  final int index2;
  bool selected;
  final bool mergeable;

  MergeOption({
    required this.index1,
    required this.index2,
    required this.mergeable,
    this.selected = false,
  });
}

class _HomeScreenState extends State<HomeScreen> {
  late AppLocalizations t;
  final List<File> _images = [];
  File? _pdfFile;
  String? _pdfFileName;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _fileNameController = TextEditingController();
  final int _maxImages = 10;
  bool _isConverting = false;
  bool _needsReconversion = false;
  final List<RecentFile> _convertedFiles = [];
  late SharedPreferences _prefs;
  final Map<String, Uint8List> _thumbnailCache = {};
  final Map<String, Map<String, dynamic>> _pdfDetailsCache = {};
  final _scrollController = ScrollController();

  bool canFitBothPortraitScaled(img.Image a, img.Image b) {
    const portraitThresholdW = 1240;
    const portraitThresholdH = 1754;

    final scaleA = portraitThresholdW / a.width;
    final scaleB = portraitThresholdW / b.width;

    final scaledHeightA = a.height * scaleA;
    final scaledHeightB = b.height * scaleB;

    return (scaledHeightA + scaledHeightB) <= portraitThresholdH;
  }

  bool canFitBothLandscapeScaled(img.Image a, img.Image b) {
    const landscapeThresholdW = 1754;
    const landscapeThresholdH = 1240;

    final scaleA = landscapeThresholdH / a.height;
    final scaleB = landscapeThresholdH / b.height;

    final scaledWidthA = a.width * scaleA;
    final scaledWidthB = b.width * scaleB;

    return (scaledWidthA + scaledWidthB) <= landscapeThresholdW;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    t = AppLocalizations.of(context)!;
  }

  Future<void> _changeLanguage(String langCode) async {
    // Save language to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', langCode);

    // Change locale in app
    widget.onLocaleChanged?.call(Locale(langCode));
  }

  @override
  void initState() {
    super.initState();
    widget.onLocaleChanged?.call(widget.initialLocale);
    _initPrefs();
  }

  @override
  void dispose() {
    _fileNameController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    final t = AppLocalizations.of(context);
    return (await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(t.exitApp),
            content: Text(t.areYouSureExit),
            actions: <Widget>[
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  t.ok,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  t.cancel,
                ),
              ),
            ],
          ),
        )) ??
        false;
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _loadRecentFiles();
  }

  Future<void> _loadRecentFiles() async {
    final jsonList = _prefs.getStringList('recentFiles') ?? [];
    setState(() {
      _convertedFiles.clear();
      _convertedFiles.addAll(jsonList
          .map((json) => RecentFile.fromJson(jsonDecode(json)))
          .where((file) => File(file.file.path).existsSync()));
    });
  }

  Future<void> _saveRecentFiles() async {
    final jsonList =
        _convertedFiles.map((file) => jsonEncode(file.toJson())).toList();
    await _prefs.setStringList('recentFiles', jsonList);
  }

  Future<void> _addRecentFile(File file) async {
    final recentFile = RecentFile(
      file: file,
      convertedTime: DateTime.now(),
    );
    setState(() {
      _convertedFiles.insert(0, recentFile);
      if (_convertedFiles.length > 10) {
        _convertedFiles.removeLast();
      }
    });
    await _saveRecentFiles();
  }

  Future<void> _pickImages() async {
    final t = AppLocalizations.of(context);
    try {
      final List<XFile>? selectedFiles = await _picker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (selectedFiles != null && selectedFiles.isNotEmpty) {
        final existingPaths = _images.map((file) => file.path).toSet();
        final newFiles = selectedFiles
            .map((file) => File(file.path))
            .where((file) => !existingPaths.contains(file.path))
            .toList();

        if (newFiles.isEmpty) return;

        final combined = [..._images, ...newFiles];
        final trimmedList = combined.length > _maxImages
            ? combined.sublist(0, _maxImages)
            : combined;

        if (combined.length > _maxImages) {
          showDialog(
            context: context,
            barrierDismissible: false, // user can’t tap outside to dismiss
            builder: (ctx) => AlertDialog(
              title: Text(t.limitReached),
              content: Text(t.onlyFirstImagesSelected(10)),
            ),
          );

          // auto‐close after 1.5 seconds
          Future.delayed(Duration(milliseconds: 2000), () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          });
        }

        setState(() {
          _images.clear();
          _images.addAll(trimmedList);
          _needsReconversion = true;
        });
      }
    } catch (e) {
      _showCenterMessage(t.errorPickingImages);
      debugPrint("Error picking images: $e");
    }
  }

  Future<void> _showOpenPdfDialog(File pdfFile) async {
    final t = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(t.pdfGenerated),
          content: Text(t.openPdfPrompt),
          actions: <Widget>[
            ElevatedButton(
              child: Text(t.open),
              onPressed: () {
                OpenFile.open(pdfFile.path);
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(t.cancel),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _convertToPdf() async {
    final t = AppLocalizations.of(context);
    if (_images.isEmpty) {
      _showCenterMessage(t.pickImagesFromGallery);
      return;
    }

    setState(() {
      _isConverting = true;
    });

    try {
      final pdf = pw.Document();

      // Step 1️⃣ → Detect possible merge pairs (non-overlapping)
      List<MergeOption> options = [];
      int i = 0;
      while (i < _images.length - 1) {
        final bytes1 = await _images[i].readAsBytes();
        final decoded1 = img.decodeImage(bytes1)!;

        final bytes2 = await _images[i + 1].readAsBytes();
        final decoded2 = img.decodeImage(bytes2)!;

        final canFitPortrait = canFitBothPortraitScaled(decoded1, decoded2);
        final canFitLandscape = canFitBothLandscapeScaled(decoded1, decoded2);

        if (canFitPortrait || canFitLandscape) {
          options.add(MergeOption(
            index1: i,
            index2: i + 1,
            mergeable: true,
            selected: false,
          ));
          i += 2; // skip next since it's already paired
        } else {
          i++;
        }
      }

      // Step 2️⃣ → If there are merge options, show dialog before proceeding
      if (options.isNotEmpty) {
        final shouldContinue = await showDialog<bool>(
          context: context,
          builder: (_) {
            return StatefulBuilder(
              builder: (ctx, setState) {
                return AlertDialog(
                  title: const Text("Merge Options"),
                  content: SingleChildScrollView(
                    child: Column(
                      children: options.map((opt) {
                        final file1 = _images[opt.index1];
                        final file2 = _images[opt.index2];

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Merge image ${opt.index1 + 1}"),
                            const SizedBox(height: 4),
                            Image.file(file1, height: 80, fit: BoxFit.cover),
                            const SizedBox(height: 8),

                            // Row with "+ Merage image 2" and checkbox
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(" With image ${opt.index2 + 1}"),
                                Checkbox(
                                  value: opt.selected,
                                  onChanged: (val) {
                                    setState(() {
                                      opt.selected = val ?? false;
                                    });
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Image.file(file2, height: 80, fit: BoxFit.cover),
                            const Divider(height: 24),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(ctx, false), // Cancel pressed
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.pop(ctx, true), // Continue pressed
                      child: const Text("Continue"),
                    ),
                  ],
                );
              },
            );
          },
        );

        if (shouldContinue != true) {
          setState(() => _isConverting = false);
          return; // user cancelled
        }
      }

      // Step 3️⃣ → Generate PDF respecting selected merges
      for (int i = 0; i < _images.length; i++) {
        final bytes1 = await _images[i].readAsBytes();
        final img1 = pw.MemoryImage(bytes1);

        // Check if this image is part of a selected merge
        final mergeOpt = options.firstWhere(
          (o) => o.index1 == i && o.selected,
          orElse: () => MergeOption(
              index1: -1, index2: -1, mergeable: false, selected: false),
        );

        pw.Widget content;

        if (mergeOpt.selected) {
          final bytes2 = await _images[i + 1].readAsBytes();
          final img2 = pw.MemoryImage(bytes2);

          content = pw.Center(
            child: pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              crossAxisAlignment:
                  pw.CrossAxisAlignment.center, // center horizontally
              children: [
                pw.Expanded(
                  child: pw.Container(
                    alignment: pw.Alignment.center,
                    child: pw.Image(img1, fit: pw.BoxFit.contain),
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Expanded(
                  child: pw.Container(
                    alignment: pw.Alignment.center,
                    child: pw.Image(img2, fit: pw.BoxFit.contain),
                  ),
                ),
              ],
            ),
          );
          i++; // skip next since it’s merged
        } else {
          content = pw.Center(child: pw.Image(img1, fit: pw.BoxFit.contain));
        }

        pdf.addPage(pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context ctx) => content,
        ));
      }

      // Step 4️⃣ → Save PDF
      final dir = await getApplicationDocumentsDirectory();
      final randomFileName = _generateTimeStampFileName();
      final outputFile = File("${dir.path}/$randomFileName");
      await outputFile.writeAsBytes(await pdf.save());

      await _addRecentFile(outputFile);

      setState(() {
        _pdfFile = outputFile;
        _pdfFileName = randomFileName;
        _needsReconversion = false;
      });

      _showOpenPdfDialog(outputFile);
    } catch (e) {
      _showCenterMessage(t.errorWhileConvertingPdf);
      debugPrint("PDF conversion error: $e");
    } finally {
      setState(() {
        _isConverting = false;
      });
    }
  }

  // Future<void> _convertToPdfWithOptions(List<MergeOption> options) async {
  //   final pdf = pw.Document();

  //   for (int i = 0; i < _images.length; i++) {
  //     final bytes1 = await _images[i].readAsBytes();
  //     final img1 = pw.MemoryImage(bytes1);

  //     //only merge if user selected i
  //     final mergeOpt = options.firstWhere(
  //       (o) => o.index1 == i && o.selected,
  //       orElse: () => MergeOption(
  //           index1: -1, index2: -1, mergeable: false, selected: false),
  //     );

  //     pw.Widget content;

  //     if (mergeOpt.selected) {
  //       // merge with next because user explicity selected it
  //       final bytes2 = await _images[i + 1].readAsBytes();
  //       final img2 = pw.MemoryImage(bytes2);

  //       content = pw.Column(
  //         children: [
  //           pw.Expanded(child: pw.Image(img1, fit: pw.BoxFit.contain)),
  //           pw.SizedBox(height: 8),
  //           pw.Expanded(child: pw.Image(img2, fit: pw.BoxFit.contain)),
  //         ],
  //       );
  //       i++;
  //     } else {
  //       // Defualt one image per page
  //       content = pw.Center(child: pw.Image(img1, fit: pw.BoxFit.contain));
  //     }

  //     pdf.addPage(
  //       pw.Page(pageFormat: PdfPageFormat.a4, build: (ctx) => content),
  //     );
  //   }

  //   final dir = await getApplicationDocumentsDirectory();
  //   final randomFileName = _generateTimeStampFileName();
  //   final outputFile = File("${dir.path}/$randomFileName");
  //   await outputFile.writeAsBytes(await pdf.save());

  //   await _addRecentFile(outputFile);

  //   setState(() {
  //     _pdfFile = outputFile;
  //     _pdfFileName = randomFileName;
  //     _needsReconversion = false;
  //   });

  //   _showOpenPdfDialog(outputFile);
  // }

  Future<void> _checkMergeableImages() async {
    List<MergeOption> options = [];

    int i = 0;
    while (i < _images.length - 1) {
      final bytes1 = await _images[i].readAsBytes();
      final decoded1 = img.decodeImage(bytes1)!;

      final bytes2 = await _images[i + 1].readAsBytes();
      final decoded2 = img.decodeImage(bytes2)!;

      final canFitPortrait = canFitBothPortraitScaled(decoded1, decoded2);
      final canFitLandscape = canFitBothLandscapeScaled(decoded1, decoded2);

      if (canFitPortrait || canFitLandscape) {
        options.add(MergeOption(
          index1: i,
          index2: i + 1,
          mergeable: true,
          selected: false,
        ));
        i += 2; // ✅ skip next because it's already paired
      } else {
        i++;
      }
    }

    if (options.isNotEmpty) {
      _showMergeDialog(options);
    } else {
      _convertToPdf(); // no merge options → normal flow
    }
  }

  Future<List<MergeOption>?> _showMergeDialog(List<MergeOption> options) async {
    return await showDialog<List<MergeOption>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text("Merge Options"),
              content: SingleChildScrollView(
                child: Column(
                  children: options.map((opt) {
                    final file1 = _images[opt.index1];
                    final file2 = _images[opt.index2];
                    return CheckboxListTile(
                      value: opt.selected,
                      onChanged: (val) {
                        setState(() {
                          opt.selected = val ?? false;
                        });
                      },
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              "Merge image ${opt.index1 + 1} + image ${opt.index2 + 1}"),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Column(
                              children: [
                                Image.file(
                                  file1,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                                const Divider(height: 2, color: Colors.black26),
                                Image.file(
                                  file2,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, null), // Cancel
                  child: Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.pop(context, options), // Return selected
                  child: Text("Continue"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _takePhoto() async {
    final t = AppLocalizations.of(context);
    try {
      // final ImagePicker picker = ImagePicker();
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

      if (photo == null) return;
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileName = path.basename(photo.path);
      final String savedPath = path.join(appDir.path, fileName);
      final File savedImage = await File(photo.path).copy(savedPath);

      setState(() {
        _images.add(savedImage);
        _needsReconversion = true;
      });

      _showCenterMessage(t.photoAddedSuccessfully);
    } catch (e) {
      debugPrint("Error taking photo: $e");
      _showCenterMessage("Error taking photo: $e");
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return "${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB";
    } else if (bytes >= 1024) {
      return "${(bytes / 1024).toStringAsFixed(2)} KB";
    }
    return "$bytes B";
  }

  // String _generateRandomFileName() {
  //   const chars =
  //       'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  //   final rand = Random();
  //   final randomStr =
  //       List.generate(4, (index) => chars[rand.nextInt(chars.length)]).join();
  //   return 'Converted_images_$randomStr.pdf';
  // }

  String _generateTimeStampFileName() {
    final now = DateTime.now();
    final formatted =
        "${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}"
        "${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}"
        "${now.millisecond}";
    return "$formatted.pdf";
  }

  Future<Map<String, dynamic>> _getPdfDetails(File pdfFile) async {
    if (_pdfDetailsCache.containsKey(pdfFile.path)) {
      return _pdfDetailsCache[pdfFile.path]!;
    }

    try {
      final doc = await pdf_render.PdfDocument.openFile(pdfFile.path);
      final pageCount = doc.pageCount;
      await doc.dispose();

      final details = {
        'pageCount': pageCount,
        'size': pdfFile.lengthSync(),
      };

      _pdfDetailsCache[pdfFile.path] = details;
      return details;
    } catch (e) {
      debugPrint("Error getting PDF details: $e");
      return {
        'pageCount': '?',
        'size': pdfFile.lengthSync(),
      };
    }
  }

  Future<void> _shareFile(int index) async {
    final t = AppLocalizations.of(context);
    try {
      final file = _convertedFiles[index].file;
      if (await file.exists()) {
        await Share.shareXFiles(
          [XFile(file.path)],
          text: t.hereIsYourPdfFile,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
            t.fileDoesNotExist,
          )),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sharing file: $e')),
      );
    }
  }

  Future<void> _editFileName(int index) async {
    final t = AppLocalizations.of(context);
    final file = _convertedFiles[index].file;
    final currentName = file.path.split('/').last;

    _fileNameController.text = currentName;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.editFileName),
        content: TextField(
          controller: _fileNameController,
          decoration: InputDecoration(
            labelText: t.fileName,
            hintText: t.enterNewName,
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              final newName = _fileNameController.text.trim();
              if (newName.isNotEmpty) {
                final newPath =
                    file.parent.path + Platform.pathSeparator + newName;
                try {
                  final renamedFile = await file.rename(newPath);
                  setState(() {
                    _convertedFiles[index] = RecentFile(
                      file: renamedFile,
                      convertedTime: _convertedFiles[index].convertedTime,
                    );
                    // Clear cache for old path
                    _thumbnailCache.remove(file.path);
                    _pdfDetailsCache.remove(file.path);
                  });
                  await _saveRecentFiles();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error renaming file: $e')),
                  );
                }
              }
              Navigator.pop(context);
            },
            child: Text(t.save),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancel),
          ),
        ],
      ),
    );
  }

  void _deleteFile(int index) {
    final t = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deleteFile),
        content: Text(
          t.deletePdfPrompt,
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              final file = _convertedFiles[index].file;
              try {
                if (file.existsSync()) {
                  file.deleteSync();
                }
                setState(() {
                  _convertedFiles.removeAt(index);
                  _thumbnailCache.remove(file.path);
                  _pdfDetailsCache.remove(file.path);
                });
                await _saveRecentFiles();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(t.fileDeleted),
                    duration: Duration(seconds: 2),
                  ),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Error deleting file: $e"),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: Text(t.delete),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancel),
          ),
        ],
      ),
    );
  }

  Future<Uint8List?> _generatePdfThumbnail(String pdfPath) async {
    if (_thumbnailCache.containsKey(pdfPath)) {
      return _thumbnailCache[pdfPath];
    }

    try {
      final doc = await pdf_render.PdfDocument.openFile(pdfPath);
      final page = await doc.getPage(1);
      final pageImage = await page.render(width: 300, height: 200);
      final image = await pageImage.createImageIfNotAvailable();
      final pngBytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await doc.dispose();

      if (pngBytes != null) {
        final bytes = pngBytes.buffer.asUint8List();
        _thumbnailCache[pdfPath] = bytes;
        return bytes;
      }
    } catch (e) {
      debugPrint("Error generating thumbnail: $e");
    }
    return null;
  }

  Future<void> _showCenterMessage(String msg) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            msg,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
    await Future.delayed(Duration(seconds: 2));
    if (mounted) Navigator.of(context).pop();
  }

  void _showRemoveImageDialog(int index) {
    final t = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.removeThisImage),
        content: Text(t.removeImagePrompt),
        actions: [
          ElevatedButton(
            onPressed: () {
              setState(() {
                _images.removeAt(index);
                _needsReconversion = true;
              });
              Navigator.pop(context);
            },
            child: Text(
              t.ok,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              t.cancel,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfPreview(RecentFile recentFile, int index) {
    final t = AppLocalizations.of(context);
    final fileName = recentFile.file.path.split('/').last;
    final formattedTime =
        DateFormat('yyyy-MM-dd hh:mm a').format(recentFile.convertedTime);

    return GestureDetector(
      onTap: () async {
        if (await recentFile.file.exists()) {
          final result = await OpenFile.open(recentFile.file.path);
          if (result.type != ResultType.done) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Could not open PDF: ${result.message}')),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t.fileDoesNotExist)),
          );
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blue.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1) PDF thumbnail
            FutureBuilder<Uint8List?>(
              future: _generatePdfThumbnail(recentFile.file.path),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data != null) {
                  return ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                    child: Image.memory(
                      snapshot.data!,
                      width: double.infinity,
                      height: 150,
                      fit: BoxFit.cover,
                    ),
                  );
                } else {
                  return Container(
                    height: 150,
                    width: double.infinity,
                    color: Colors.black,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
              },
            ),

            // 2) Info area with background
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2a) Title row (icon+filename+button)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.picture_as_pdf, color: Colors.red, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            fileName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              margin: EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(),
                                icon: Icon(Icons.share,
                                    size: 15, color: Colors.blue),
                                onPressed: () => _shareFile(index),
                              ),
                            ),
                            Container(
                              width: 30,
                              height: 30,
                              margin: EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(),
                                icon: Icon(Icons.edit,
                                    size: 15, color: Colors.orange),
                                onPressed: () => _editFileName(index),
                              ),
                            ),
                            Container(
                              width: 30,
                              height: 30,
                              margin: EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(),
                                icon: Icon(Icons.delete,
                                    size: 15, color: Colors.red),
                                onPressed: () => _deleteFile(index),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 8),

                  // 2b) Details text with its own bg
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: FutureBuilder<Map<String, dynamic>>(
                      future: _getPdfDetails(recentFile.file),
                      builder: (context, snapshot) {
                        final details = snapshot.data ??
                            {
                              'pageCount': '?',
                              'size': recentFile.file.lengthSync(),
                            };
                        return Text(
                          '${details['pageCount']} pages • '
                          '${_formatFileSize(details['size'])} •PDF: $formattedTime',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGrid() {
    return Container(
      height: 300,
      child: ReorderableGridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount:
            _images.length < _maxImages ? _images.length + 1 : _images.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemBuilder: (context, index) {
          if (index < _images.length) {
            return Container(
              key: ValueKey(_images[index]),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.file(
                      _images[index],
                      fit: BoxFit.cover,
                      cacheWidth:
                          (MediaQuery.of(context).size.width ~/ 4).toInt(),
                      cacheHeight: 300,
                    ),
                  ),
                  Positioned(
                    bottom: 0.0,
                    left: 0.0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0.0,
                    right: 0.0,
                    child: GestureDetector(
                      onTap: () => _showRemoveImageDialog(index),
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 3,
                              offset: Offset(0, 0),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.cancel_sharp,
                          size: 17,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else {
            return Container(
              key: const ValueKey("add_button"),
              child: GestureDetector(
                onTap: _pickImages,
                child: Container(
                  color: Colors.grey.shade300,
                  child: Center(
                    child: Icon(Icons.add, size: 40, color: Colors.black54),
                  ),
                ),
              ),
            );
          }
        },
        onReorder: (oldIndex, newIndex) {
          if (oldIndex >= _images.length || newIndex >= _images.length) return;
          setState(() {
            final image = _images.removeAt(oldIndex);
            _images.insert(newIndex, image);
            _needsReconversion = true;
          });
        },
      ),
    );
  }

  Widget _buildActionButtons() {
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            icon: Icon(Icons.picture_as_pdf, size: 20),
            label: Text(t.createNewPdf),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () async {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CreatePdfScreen()),
              );
            },
          ),
        ),
        SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            icon: Icon(Icons.image, size: 20),
            label: Text(t.browseFromGallery),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: _pickImages,
          ),
        ),
        SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            icon: Icon(Icons.camera_alt, size: 20),
            label: Text(t.camera),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: _takePhoto,
          ),
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  icon: Icon(Icons.picture_as_pdf, size: 20),
                  label: Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Text(t.convertToPdf),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _needsReconversion ? _convertToPdf : null,
                  // onPressed: () {
                  //   _checkMergeableImages();
                  // },
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  icon: Icon(Icons.visibility, size: 20),
                  label: Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Text(t.viewPdf),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _pdfFile != null
                      ? () => OpenFile.open(_pdfFile!.path)
                      : null,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              t.imageToPdf,
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.language),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LanguageSelectionScreen(
                        initialLocale: Localizations.localeOf(context),
                        isFirstRun: false,
                        onLocaleSelected: widget.onLocaleChanged ?? (Locale) {},
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  children: [
                    if (_pdfFileName != null && _images.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white, // background color
                                borderRadius:
                                    BorderRadius.circular(6), // rounded corners
                              ),
                              padding: EdgeInsets.all(
                                  4), // space around the IconButton
                              child: IconButton(
                                //padding: EdgeInsets.zero,
                                icon: Icon(
                                  Icons.clear_all,
                                  size: 20,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(t.deleteConfirmation),
                                      content: Text(
                                        t.clearScreenPrompt,
                                      ),
                                      actions: [
                                        ElevatedButton(
                                          onPressed: () {
                                            setState(() {
                                              _images.clear();
                                              _needsReconversion = true;
                                            });
                                            Navigator.of(context).pop();
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  t.selectedImagesCleared,
                                                ),
                                                duration: Duration(seconds: 2),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            t.ok,
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: Text(t.cancel),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    _images.isNotEmpty
                        ? Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: _buildImageGrid(),
                          )
                        : Center(
                            child: Image.asset('assets/pfdtheme.png',
                                height: 290, width: 325),
                          ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: _buildActionButtons(),
                    ),
                    if (_convertedFiles.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Text(
                          t.recentFiles,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (_convertedFiles.isNotEmpty)
                      ListView.builder(
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: _convertedFiles.length,
                        itemBuilder: (context, index) {
                          return _buildPdfPreview(
                              _convertedFiles[index], index);
                        },
                      ),
                  ],
                ),
              ),
              if (_isConverting)
                Container(
                  color: Colors.black26,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          ),
        ));
  }
}
