// import 'dart:io';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../models/recent_file.dart';
// import '../l10n/app_localizations.dart';

// class PdfPreviewCard extends StatelessWidget {
//   final RecentFile recentFile;
//   final int index;
//   final Future<Uint8List?> Function(String) generateThumbnail;
//   final Future<Map<String, dynamic>> Function(File) getPdfDetails;
//   final void Function(int) onShare;
//   final void Function(int) onEdit;
//   final void Function(int) onDelete;
//   final void Function(File) onOpen;

//   const PdfPreviewCard({
//     super.key,
//     required this.recentFile,
//     required this.index,
//     required this.generateThumbnail,
//     required this.getPdfDetails,
//     required this.onShare,
//     required this.onEdit,
//     required this.onDelete,
//     required this.onOpen,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final t = AppLocalizations.of(context);
//     final fileName = recentFile.file.path.split('/').last;
//     final formattedTime =
//         DateFormat('yyyy-MM-dd hh:mm a').format(recentFile.convertedTime);

//     return GestureDetector(
//       onTap: () async => onOpen(recentFile.file),
//       child: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         decoration: BoxDecoration(
//           border: Border.all(color: Colors.blue.shade300),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Thumbnail
//             FutureBuilder<Uint8List?>(
//               future: generateThumbnail(recentFile.file.path),
//               builder: (context, snapshot) {
//                 if (snapshot.hasData && snapshot.data != null) {
//                   return ClipRRect(
//                     borderRadius: const BorderRadius.only(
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
//                 }
//                 return Container(
//                   height: 150,
//                   width: double.infinity,
//                   color: Colors.black12,
//                   child: const Center(child: CircularProgressIndicator()),
//                 );
//               },
//             ),

//             // Info section
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade100,
//                 borderRadius: const BorderRadius.only(
//                   bottomLeft: Radius.circular(8),
//                   bottomRight: Radius.circular(8),
//                 ),
//               ),
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 children: [
//                   // File name + buttons
//                   Row(
//                     children: [
//                       const Icon(Icons.picture_as_pdf, color: Colors.red),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           fileName,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(
//                               fontSize: 16, fontWeight: FontWeight.w500),
//                         ),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.share, color: Colors.blue),
//                         onPressed: () => onShare(index),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.edit, color: Colors.orange),
//                         onPressed: () => onEdit(index),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.delete, color: Colors.red),
//                         onPressed: () => onDelete(index),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 8),

//                   // PDF details
//                   FutureBuilder<Map<String, dynamic>>(
//                     future: getPdfDetails(recentFile.file),
//                     builder: (context, snapshot) {
//                       final details = snapshot.data ??
//                           {
//                             'pageCount': '?',
//                             'size': recentFile.file.lengthSync(),
//                           };
//                       return Text(
//                         '${details['pageCount']} pages • ${_formatFileSize(details['size'])} • PDF • Converted: $formattedTime',
//                         style:
//                             const TextStyle(fontSize: 14, color: Colors.black),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   static String _formatFileSize(int bytes) {
//     if (bytes >= 1024 * 1024) {
//       return "${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB";
//     } else if (bytes >= 1024) {
//       return "${(bytes / 1024).toStringAsFixed(2)} KB";
//     }
//     return "$bytes B";
//   }
// }
