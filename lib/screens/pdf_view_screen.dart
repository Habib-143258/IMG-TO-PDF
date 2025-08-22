import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import '../l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recent_file.dart';
import 'dart:ui' as ui;
import 'package:pdf_render/pdf_render.dart' as pdf_render;

class PdfViewScreen extends StatefulWidget {
  final String pdfPath;

  const PdfViewScreen({Key? key, required this.pdfPath}) : super(key: key);

  @override
  _PdfViewScreenState createState() => _PdfViewScreenState();
}

class _PdfViewScreenState extends State<PdfViewScreen> {
  final TextEditingController _fileNameController = TextEditingController();
  final List<RecentFile> _convertedFiles = [];
  final Map<String, Uint8List> _thumbnailCache = {};
  final Map<String, Map<String, dynamic>> _pdfDetailsCache = {};
  late SharedPreferences _prefs;

  @override
  void initState() {
    super.initState();
    _initPrefs();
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

  String _formatFileSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return "${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB";
    } else if (bytes >= 1024) {
      return "${(bytes / 1024).toStringAsFixed(2)} KB";
    }
    return "$bytes B";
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
                  // 2a) Title row with its own bg
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        Icon(Icons.picture_as_pdf, color: Colors.red, size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            fileName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: IconButton(
                            icon:
                                Icon(Icons.share, size: 20, color: Colors.blue),
                            onPressed: () => _shareFile(index),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: IconButton(
                            icon: Icon(Icons.edit,
                                size: 20, color: Colors.orange),
                            onPressed: () => _editFileName(index),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: IconButton(
                            icon:
                                Icon(Icons.delete, size: 20, color: Colors.red),
                            onPressed: () => _deleteFile(index),
                          ),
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
                          '${_formatFileSize(details['size'])} • PDF • Converted: $formattedTime',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(AppLocalizations.of(context).viewPdf), // Example localization
      ),
      body: _convertedFiles.isEmpty
          ? Center(
              child: Text(AppLocalizations.of(context).noRecentFiles),
            )
          : ListView.builder(
              itemCount: _convertedFiles.length,
              itemBuilder: (context, index) {
                return _buildPdfPreview(_convertedFiles[index], index);
              },
            ),
    );
  }
}
