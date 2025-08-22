// import 'package:app_demo/screens/create_pdf_screen.dart';
// import 'dart:ffi';
// import 'dart:collection';
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'dart:math';
// import 'dart:typed_data';
// import 'dart:ui' as ui;
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:path/path.dart' as path;
// import 'package:share_plus/share_plus.dart';
// import 'package:open_file/open_file.dart';
// import 'package:reorderable_grid_view/reorderable_grid_view.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:pdf_render/pdf_render.dart' as pdf_render;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter_localizations/flutter_localizations.dart';
// import 'dart:convert';
// import 'package:flutter/services.dart';

// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Image to PDF',
//       home: ImageToPdfPage(),
//       debugShowCheckedModeBanner: false,
//     );
//   }
// }

// class RecentFile {
//   final File file;
//   final DateTime convertedTime;

//   RecentFile({
//     required this.file,
//     required this.convertedTime,
//   });

//   Map<String, dynamic> toJson() => {
//         'path': file.path,
//         'convertedTime': convertedTime.toIso8601String(),
//       };

//   static RecentFile fromJson(Map<String, dynamic> json) => RecentFile(
//         file: File(json['path']),
//         convertedTime: DateTime.parse(json['convertedTime']),
//       );
// }

// class ImageToPdfPage extends StatefulWidget {
//   @override
//   _ImageToPdfPageState createState() => _ImageToPdfPageState();
// }

// class _ImageToPdfPageState extends State<ImageToPdfPage> {
//   final List<File> _images = [];
//   File? _pdfFile;
//   String? _pdfFileName;
//   final ImagePicker _picker = ImagePicker();
//   final TextEditingController _fileNameController = TextEditingController();
//   final int _maxImages = 10;
//   bool _isConverting = false;
//   bool _needsReconversion = false;
//   final List<RecentFile> _convertedFiles = [];
//   late SharedPreferences _prefs;
//   final Map<String, Uint8List> _thumbnailCache = {};
//   final Map<String, Map<String, dynamic>> _pdfDetailsCache = {};
//   final _scrollController = ScrollController();

//   @override
//   void initState() {
//     super.initState();
//     _initPrefs();
//   }

//   @override
//   void dispose() {
//     _fileNameController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }

//   Future<bool> _onWillPop() async {
//     return (await showDialog(
//           context: context,
//           builder: (context) => AlertDialog(
//             title: Text('Exit App'),
//             content: Text('Are you sure you want to exit?'),
//             actions: <Widget>[
//               ElevatedButton(
//                 onPressed: () => Navigator.of(context).pop(true),
//                 child: Text('OK'),
//               ),
//               TextButton(
//                 onPressed: () => Navigator.of(context).pop(false),
//                 child: Text('Cancel'),
//               ),
//             ],
//           ),
//         )) ??
//         false;
//   }

//   Future<void> _initPrefs() async {
//     _prefs = await SharedPreferences.getInstance();
//     _loadRecentFiles();
//   }

//   Future<void> _loadRecentFiles() async {
//     final jsonList = _prefs.getStringList('recentFiles') ?? [];
//     setState(() {
//       _convertedFiles.clear();
//       _convertedFiles.addAll(jsonList
//           .map((json) => RecentFile.fromJson(jsonDecode(json)))
//           .where((file) => File(file.file.path).existsSync()));
//     });
//   }

//   Future<void> _saveRecentFiles() async {
//     final jsonList =
//         _convertedFiles.map((file) => jsonEncode(file.toJson())).toList();
//     await _prefs.setStringList('recentFiles', jsonList);
//   }

//   Future<void> _addRecentFile(File file) async {
//     final recentFile = RecentFile(
//       file: file,
//       convertedTime: DateTime.now(),
//     );
//     setState(() {
//       _convertedFiles.insert(0, recentFile);
//       if (_convertedFiles.length > 10) {
//         _convertedFiles.removeLast();
//       }
//     });
//     await _saveRecentFiles();
//   }

//   Future<void> _pickImages() async {
//     try {
//       final List<XFile>? selectedFiles = await _picker.pickMultiImage(
//         maxWidth: 1024,
//         maxHeight: 1024,
//         imageQuality: 85,
//       );
//       if (selectedFiles != null && selectedFiles.isNotEmpty) {
//         final existingPaths = _images.map((file) => file.path).toSet();
//         final newFiles = selectedFiles
//             .map((file) => File(file.path))
//             .where((file) => !existingPaths.contains(file.path))
//             .toList();

//         if (newFiles.isEmpty) return;

//         final combined = [..._images, ...newFiles];
//         final trimmedList = combined.length > _maxImages
//             ? combined.sublist(0, _maxImages)
//             : combined;

//         if (combined.length > _maxImages) {
//           showDialog(
//             context: context,
//             barrierDismissible: false, // user can’t tap outside to dismiss
//             builder: (ctx) => AlertDialog(
//               title: Text('Limit Reached'),
//               content: Text('Only first $_maxImages images will be selected'),
//             ),
//           );

//           // auto‐close after 1.5 seconds
//           Future.delayed(Duration(milliseconds: 2000), () {
//             if (Navigator.of(context).canPop()) {
//               Navigator.of(context).pop();
//             }
//           });
//         }

//         setState(() {
//           _images.clear();
//           _images.addAll(trimmedList);
//           _needsReconversion = true;
//         });
//       }
//     } catch (e) {
//       _showCenterMessage("Error picking images");
//       debugPrint("Error picking images: $e");
//     }
//   }

//   Future<void> _showOpenPdfDialog(File pdfFile) async {
//     return showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text('PDF Generated'),
//           content: Text('Do you want to open the PDF file?'),
//           actions: <Widget>[
//             ElevatedButton(
//               child: Text('Open'),
//               onPressed: () {
//                 OpenFile.open(pdfFile.path);
//                 Navigator.of(context).pop();
//               },
//             ),
//             TextButton(
//               child: Text('Cancel'),
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _convertToPdf() async {
//     if (_images.isEmpty) {
//       _showCenterMessage("Pick images from gallery");
//       return;
//     }

//     setState(() {
//       _isConverting = true;
//     });

//     try {
//       final pdf = pw.Document();
//       final imageFutures = _images.map((imageFile) => imageFile.readAsBytes());
//       final imagesBytes = await Future.wait(imageFutures);

//       for (var imageBytes in imagesBytes) {
//         pdf.addPage(
//           pw.Page(
//             pageFormat: PdfPageFormat.a4,
//             build: (pw.Context context) => pw.Center(
//               child: pw.Image(pw.MemoryImage(imageBytes)),
//             ),
//           ),
//         );
//       }

//       final dir = await getApplicationDocumentsDirectory();
//       final randomFileName = _generateTimeStampFileName();
//       final outputFile = File("${dir.path}/$randomFileName");
//       await outputFile.writeAsBytes(await pdf.save());

//       await _addRecentFile(outputFile);

//       setState(() {
//         _pdfFile = outputFile;
//         _pdfFileName = randomFileName;
//         _needsReconversion = false;
//       });

//       _showOpenPdfDialog(outputFile);
//     } catch (e) {
//       _showCenterMessage("Error while converting PDF");
//       debugPrint("PDF conversion error: $e");
//     } finally {
//       setState(() {
//         _isConverting = false;
//       });
//     }
//   }

//   Future<void> _takePhoto() async {
//     try {
//       // final ImagePicker picker = ImagePicker();
//       final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

//       if (photo == null) return;
//       final Directory appDir = await getApplicationDocumentsDirectory();
//       final String fileName = path.basename(photo.path);
//       final String savedPath = path.join(appDir.path, fileName);
//       final File savedImage = await File(photo.path).copy(savedPath);

//       setState(() {
//         _images.add(savedImage);
//         _needsReconversion = true;
//       });

//       _showCenterMessage("Photo added successfully");
//     } catch (e) {
//       debugPrint("Error taking photo: $e");
//       _showCenterMessage("Error taking photo: $e");
//     }
//   }

//   String _formatFileSize(int bytes) {
//     if (bytes >= 1024 * 1024) {
//       return "${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB";
//     } else if (bytes >= 1024) {
//       return "${(bytes / 1024).toStringAsFixed(2)} KB";
//     }
//     return "$bytes B";
//   }

//   // String _generateRandomFileName() {
//   //   const chars =
//   //       'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
//   //   final rand = Random();
//   //   final randomStr =
//   //       List.generate(4, (index) => chars[rand.nextInt(chars.length)]).join();
//   //   return 'Converted_images_$randomStr.pdf';
//   // }

//   String _generateTimeStampFileName() {
//     final now = DateTime.now();
//     final formatted =
//         "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}"
//         "${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}"
//         "${now.millisecond}";
//     return "$formatted.pdf";
//   }

//   Future<Map<String, dynamic>> _getPdfDetails(File pdfFile) async {
//     if (_pdfDetailsCache.containsKey(pdfFile.path)) {
//       return _pdfDetailsCache[pdfFile.path]!;
//     }

//     try {
//       final doc = await pdf_render.PdfDocument.openFile(pdfFile.path);
//       final pageCount = doc.pageCount;
//       await doc.dispose();

//       final details = {
//         'pageCount': pageCount,
//         'size': pdfFile.lengthSync(),
//       };

//       _pdfDetailsCache[pdfFile.path] = details;
//       return details;
//     } catch (e) {
//       debugPrint("Error getting PDF details: $e");
//       return {
//         'pageCount': '?',
//         'size': pdfFile.lengthSync(),
//       };
//     }
//   }

//   Future<void> _shareFile(int index) async {
//     try {
//       final file = _convertedFiles[index].file;
//       if (await file.exists()) {
//         await Share.shareXFiles([XFile(file.path)],
//             text: 'Here is your PDF file.');
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('File does not exist')),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error sharing file: $e')),
//       );
//     }
//   }

//   Future<void> _editFileName(int index) async {
//     final file = _convertedFiles[index].file;
//     final currentName = file.path.split('/').last;

//     _fileNameController.text = currentName;

//     await showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text("Edit File Name"),
//         content: TextField(
//           controller: _fileNameController,
//           decoration: InputDecoration(
//             labelText: "File Name",
//             hintText: "Enter new name (e.g., myfile.pdf)",
//           ),
//         ),
//         actions: [
//           ElevatedButton(
//             onPressed: () async {
//               final newName = _fileNameController.text.trim();
//               if (newName.isNotEmpty) {
//                 final newPath =
//                     file.parent.path + Platform.pathSeparator + newName;
//                 try {
//                   final renamedFile = await file.rename(newPath);
//                   setState(() {
//                     _convertedFiles[index] = RecentFile(
//                       file: renamedFile,
//                       convertedTime: _convertedFiles[index].convertedTime,
//                     );
//                     // Clear cache for old path
//                     _thumbnailCache.remove(file.path);
//                     _pdfDetailsCache.remove(file.path);
//                   });
//                   await _saveRecentFiles();
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Error renaming file: $e')),
//                   );
//                 }
//               }
//               Navigator.pop(context);
//             },
//             child: Text("Save"),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text("Cancel"),
//           ),
//         ],
//       ),
//     );
//   }

//   void _deleteFile(int index) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text("Delete File?"),
//         content: Text("Are you sure you want to delete this PDF?"),
//         actions: [
//           ElevatedButton(
//             onPressed: () async {
//               final file = _convertedFiles[index].file;
//               try {
//                 if (file.existsSync()) {
//                   file.deleteSync();
//                 }
//                 setState(() {
//                   _convertedFiles.removeAt(index);
//                   _thumbnailCache.remove(file.path);
//                   _pdfDetailsCache.remove(file.path);
//                 });
//                 await _saveRecentFiles();
//                 Navigator.pop(context);
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text("File deleted"),
//                     duration: Duration(seconds: 2),
//                   ),
//                 );
//               } catch (e) {
//                 Navigator.pop(context);
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text("Error deleting file: $e"),
//                     duration: Duration(seconds: 2),
//                   ),
//                 );
//               }
//             },
//             child: Text("Delete"),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text("Cancel"),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<Uint8List?> _generatePdfThumbnail(String pdfPath) async {
//     if (_thumbnailCache.containsKey(pdfPath)) {
//       return _thumbnailCache[pdfPath];
//     }

//     try {
//       final doc = await pdf_render.PdfDocument.openFile(pdfPath);
//       final page = await doc.getPage(1);
//       final pageImage = await page.render(width: 300, height: 200);
//       final image = await pageImage.createImageIfNotAvailable();
//       final pngBytes = await image.toByteData(format: ui.ImageByteFormat.png);
//       await doc.dispose();

//       if (pngBytes != null) {
//         final bytes = pngBytes.buffer.asUint8List();
//         _thumbnailCache[pdfPath] = bytes;
//         return bytes;
//       }
//     } catch (e) {
//       debugPrint("Error generating thumbnail: $e");
//     }
//     return null;
//   }

//   Future<void> _showCenterMessage(String msg) async {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => Center(
//         child: Container(
//           padding: EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: Colors.black87,
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Text(
//             msg,
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 18,
//               decoration: TextDecoration.none,
//             ),
//           ),
//         ),
//       ),
//     );
//     await Future.delayed(Duration(seconds: 2));
//     if (mounted) Navigator.of(context).pop();
//   }

//   void _showRemoveImageDialog(int index) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text("Remove This Image?"),
//         content: Text("Do you want to remove this image from the selection?"),
//         actions: [
//           ElevatedButton(
//             onPressed: () {
//               setState(() {
//                 _images.removeAt(index);
//                 _needsReconversion = true;
//               });
//               Navigator.pop(context);
//             },
//             child: Text("OK"),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text("Cancel"),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPdfPreview(RecentFile recentFile, int index) {
//     final fileName = recentFile.file.path.split('/').last;
//     final formattedTime =
//         DateFormat('yyyy-MM-dd hh:mm a').format(recentFile.convertedTime);

//     return GestureDetector(
//       onTap: () async {
//         if (await recentFile.file.exists()) {
//           final result = await OpenFile.open(recentFile.file.path);
//           if (result.type != ResultType.done) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text('Could not open PDF: ${result.message}')),
//             );
//           }
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('PDF file not found!')),
//           );
//         }
//       },
//       child: Container(
//         margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         decoration: BoxDecoration(
//           border: Border.all(color: Colors.blue.shade300),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // 1) PDF thumbnail
//             FutureBuilder<Uint8List?>(
//               future: _generatePdfThumbnail(recentFile.file.path),
//               builder: (context, snapshot) {
//                 if (snapshot.hasData && snapshot.data != null) {
//                   return ClipRRect(
//                     borderRadius: BorderRadius.only(
//                       topLeft: Radius.circular(8),
//                       topRight: Radius.circular(8),
//                     ),
//                     child: Image.memory(
//                       snapshot.data!,
//                       width: double.infinity,
//                       height: 150,
//                       fit: BoxFit.cover,
//                     ),
//                   );
//                 } else {
//                   return Container(
//                     height: 150,
//                     width: double.infinity,
//                     color: Colors.black,
//                     child: Center(child: CircularProgressIndicator()),
//                   );
//                 }
//               },
//             ),

//             // 2) Info area with background
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade100,
//                 borderRadius: BorderRadius.only(
//                   bottomLeft: Radius.circular(8),
//                   bottomRight: Radius.circular(8),
//                 ),
//               ),
//               padding: EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // 2a) Title row with its own bg
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//                     child: Row(
//                       children: [
//                         Icon(Icons.picture_as_pdf, color: Colors.red, size: 24),
//                         SizedBox(width: 8),
//                         Expanded(
//                           child: Text(
//                             fileName,
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w500,
//                             ),
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                         Container(
//                           margin: EdgeInsets.symmetric(horizontal: 2),
//                           decoration: BoxDecoration(
//                             color: Colors.blue.shade50,
//                             borderRadius: BorderRadius.circular(4),
//                           ),
//                           child: IconButton(
//                             icon:
//                                 Icon(Icons.share, size: 20, color: Colors.blue),
//                             onPressed: () => _shareFile(index),
//                           ),
//                         ),
//                         Container(
//                           margin: EdgeInsets.symmetric(horizontal: 2),
//                           decoration: BoxDecoration(
//                             color: Colors.orange.shade50,
//                             borderRadius: BorderRadius.circular(4),
//                           ),
//                           child: IconButton(
//                             icon: Icon(Icons.edit,
//                                 size: 20, color: Colors.orange),
//                             onPressed: () => _editFileName(index),
//                           ),
//                         ),
//                         Container(
//                           margin: EdgeInsets.symmetric(horizontal: 2),
//                           decoration: BoxDecoration(
//                             color: Colors.red.shade50,
//                             borderRadius: BorderRadius.circular(4),
//                           ),
//                           child: IconButton(
//                             icon:
//                                 Icon(Icons.delete, size: 20, color: Colors.red),
//                             onPressed: () => _deleteFile(index),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   SizedBox(height: 8),

//                   // 2b) Details text with its own bg
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//                     child: FutureBuilder<Map<String, dynamic>>(
//                       future: _getPdfDetails(recentFile.file),
//                       builder: (context, snapshot) {
//                         final details = snapshot.data ??
//                             {
//                               'pageCount': '?',
//                               'size': recentFile.file.lengthSync(),
//                             };
//                         return Text(
//                           '${details['pageCount']} pages • '
//                           '${_formatFileSize(details['size'])} • PDF • Converted: $formattedTime',
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.black,
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildImageGrid() {
//     return Container(
//       height: 300,
//       child: ReorderableGridView.builder(
//         shrinkWrap: true,
//         physics: NeverScrollableScrollPhysics(),
//         itemCount:
//             _images.length < _maxImages ? _images.length + 1 : _images.length,
//         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 4,
//           crossAxisSpacing: 8,
//           mainAxisSpacing: 8,
//         ),
//         itemBuilder: (context, index) {
//           if (index < _images.length) {
//             return Container(
//               key: ValueKey(_images[index]),
//               child: Stack(
//                 children: [
//                   Positioned.fill(
//                     child: Image.file(
//                       _images[index],
//                       fit: BoxFit.cover,
//                       cacheWidth:
//                           (MediaQuery.of(context).size.width ~/ 4).toInt(),
//                       cacheHeight: 300,
//                     ),
//                   ),
//                   Positioned(
//                     bottom: 0.0,
//                     left: 0.0,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 6, vertical: 2),
//                       decoration: BoxDecoration(
//                         color: Colors.black54,
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Text(
//                         '${index + 1}',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 14,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                   Positioned(
//                     top: 0.0,
//                     right: 0.0,
//                     child: GestureDetector(
//                       onTap: () => _showRemoveImageDialog(index),
//                       child: Container(
//                         padding: EdgeInsets.all(4),
//                         decoration: BoxDecoration(
//                           color: Colors.grey,
//                           shape: BoxShape.circle,
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black26,
//                               blurRadius: 3,
//                               offset: Offset(0, 0),
//                             ),
//                           ],
//                         ),
//                         child: Icon(
//                           Icons.cancel_sharp,
//                           size: 17,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           } else {
//             return Container(
//               key: const ValueKey("add_button"),
//               child: GestureDetector(
//                 onTap: _pickImages,
//                 child: Container(
//                   color: Colors.grey.shade300,
//                   child: Center(
//                     child: Icon(Icons.add, size: 40, color: Colors.black54),
//                   ),
//                 ),
//               ),
//             );
//           }
//         },
//         onReorder: (oldIndex, newIndex) {
//           if (oldIndex >= _images.length || newIndex >= _images.length) return;
//           setState(() {
//             final image = _images.removeAt(oldIndex);
//             _images.insert(newIndex, image);
//             _needsReconversion = true;
//           });
//         },
//       ),
//     );
//   }

//   Widget _buildActionButtons() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         SizedBox(height: 16),
//         ElevatedButton.icon(
//           icon: Icon(Icons.picture_as_pdf),
//           label: Text("Create New PDF"),
//           onPressed: () async {
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (_) => CreatePdfScreen()),
//             );
//           },
//         ),
//         SizedBox(
//           height: 48,
//           child: ElevatedButton.icon(
//             icon: Icon(Icons.image, size: 20),
//             label: Text("Browse From Gallery"),
//             style: ElevatedButton.styleFrom(
//               padding: EdgeInsets.symmetric(vertical: 12),
//             ),
//             onPressed: _pickImages,
//           ),
//         ),
//         SizedBox(height: 16),
//         SizedBox(
//           height: 48,
//           child: ElevatedButton.icon(
//             icon: Icon(Icons.camera_alt, size: 20),
//             label: Text("Camera"),
//             style: ElevatedButton.styleFrom(
//               padding: EdgeInsets.symmetric(vertical: 12),
//             ),
//             onPressed: _takePhoto,
//           ),
//         ),
//         SizedBox(height: 12),
//         Row(
//           children: [
//             Expanded(
//               child: SizedBox(
//                 height: 48,
//                 child: ElevatedButton.icon(
//                   icon: Icon(Icons.picture_as_pdf, size: 20),
//                   label: Padding(
//                     padding: EdgeInsets.only(left: 4),
//                     child: Text("Convert to PDF"),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     padding: EdgeInsets.symmetric(vertical: 12),
//                   ),
//                   onPressed: _needsReconversion ? _convertToPdf : null,
//                 ),
//               ),
//             ),
//             SizedBox(width: 10),
//             Expanded(
//               child: SizedBox(
//                 height: 48,
//                 child: ElevatedButton.icon(
//                   icon: Icon(Icons.visibility, size: 20),
//                   label: Padding(
//                     padding: EdgeInsets.only(left: 4),
//                     child: Text("View PDF"),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     padding: EdgeInsets.symmetric(vertical: 12),
//                   ),
//                   onPressed: _pdfFile != null
//                       ? () => OpenFile.open(_pdfFile!.path)
//                       : null,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: _onWillPop,
//       child: Scaffold(
//         appBar: AppBar(
//           title: Text('Image to PDF'),
//         ),
//         body: Stack(
//           children: [
//             SingleChildScrollView(
//               controller: _scrollController,
//               padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//               child: Column(
//                 children: [
//                   if (_pdfFileName != null && _images.isNotEmpty)
//                     Padding(
//                       padding: const EdgeInsets.only(bottom: 2),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           Container(
//                             decoration: BoxDecoration(
//                               color: Colors.white, // background color
//                               borderRadius:
//                                   BorderRadius.circular(6), // rounded corners
//                             ),
//                             padding: EdgeInsets.all(
//                                 4), // space around the IconButton
//                             child: IconButton(
//                               //padding: EdgeInsets.zero,
//                               icon: Icon(
//                                 Icons.clear_all,
//                                 size: 20,
//                                 color: Colors.redAccent,
//                               ),
//                               onPressed: () {
//                                 showDialog(
//                                   context: context,
//                                   builder: (context) => AlertDialog(
//                                     title: Text("Delete Confirmation"),
//                                     content: Text(
//                                         "Are you sure you want to clear screen?"),
//                                     actions: [
//                                       ElevatedButton(
//                                         onPressed: () {
//                                           setState(() {
//                                             _images.clear();
//                                             _needsReconversion = true;
//                                           });
//                                           Navigator.of(context).pop();
//                                           ScaffoldMessenger.of(context)
//                                               .showSnackBar(
//                                             SnackBar(
//                                               content: Text(
//                                                   "Selected images cleared"),
//                                               duration: Duration(seconds: 2),
//                                             ),
//                                           );
//                                         },
//                                         child: Text("OK"),
//                                       ),
//                                       TextButton(
//                                         onPressed: () =>
//                                             Navigator.of(context).pop(),
//                                         child: Text("Cancel"),
//                                       ),
//                                     ],
//                                   ),
//                                 );
//                               },
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   _images.isNotEmpty
//                       ? Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                           child: _buildImageGrid(),
//                         )
//                       : Center(
//                           child: Image.asset('assets/pfdtheme.png',
//                               height: 290, width: 325),
//                         ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                     child: _buildActionButtons(),
//                   ),
//                   if (_convertedFiles.isNotEmpty)
//                     Padding(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 16, vertical: 8),
//                       child: Text(
//                         'Recent Files',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   if (_convertedFiles.isNotEmpty)
//                     ListView.builder(
//                       physics: NeverScrollableScrollPhysics(),
//                       shrinkWrap: true,
//                       itemCount: _convertedFiles.length,
//                       itemBuilder: (context, index) {
//                         return _buildPdfPreview(_convertedFiles[index], index);
//                       },
//                     ),
//                 ],
//               ),
//             ),
//             if (_isConverting)
//               Container(
//                 color: Colors.black26,
//                 child: Center(
//                   child: CircularProgressIndicator(),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/pdf_view_screen.dart';
import 'screens/language_selection_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  final prefs = await SharedPreferences.getInstance();
  String? savedLang = prefs.getString('selectedLanguage');
  Locale initialLocale = Locale(savedLang ?? 'en');

  runApp(MyApp(
    initialLocale: initialLocale,
    isFirstRun: savedLang == null,
  ));
  FlutterNativeSplash.remove();
}

class MyApp extends StatefulWidget {
  final Locale initialLocale;
  final bool isFirstRun;
  const MyApp({
    super.key,
    required this.initialLocale,
    required this.isFirstRun,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale;
  }

  void setLocale(Locale locale) async {
    setState(() => _locale = locale);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedLanguage', locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [
        Locale('en'),
        Locale('ur'),
        Locale('ar'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: widget.isFirstRun
          ? LanguageSelectionScreen(
              initialLocale: _locale,
              isFirstRun: true,
              onLocaleSelected: (locale) {
                setLocale(locale);
                Future.microtask(() {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HomeScreen(
                        initialLocale: locale,
                        onLocaleChanged: setLocale,
                        isFirstRun: false,
                      ),
                    ),
                  );
                });
              },
            )
          : HomeScreen(
              initialLocale: _locale,
              onLocaleChanged: setLocale,
              isFirstRun: false,
            ),
    );
  }
}
