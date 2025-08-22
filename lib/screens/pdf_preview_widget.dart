import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:app_demo/l10n/app_localizations.dart';
import '../models/recent_file.dart';
import 'package:share_plus/share_plus.dart';

class PdfPreviewWidget extends StatelessWidget {
  final RecentFile recentFile;
  final int index;
  final Future<Uint8List?> Function(String) generatePdfThumbnail;
  final Future<Map<String, dynamic>> Function(File) getPdfDetails;
  final void Function(int) onShare;
  final void Function(int) onEditFileName;
  final void Function(int) onDeleteFile;

  const PdfPreviewWidget({
    Key? key,
    required this.recentFile,
    required this.index,
    required this.generatePdfThumbnail,
    required this.getPdfDetails,
    required this.onShare,
    required this.onEditFileName,
    required this.onDeleteFile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
            FutureBuilder<Uint8List?>(
              future: generatePdfThumbnail(recentFile.file.path),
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
                                onPressed: () => onShare(index),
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
                                onPressed: () => onEditFileName(index),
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
                                onPressed: () => onDeleteFile(index),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: FutureBuilder<Map<String, dynamic>>(
                      future: getPdfDetails(recentFile.file),
                      builder: (context, snapshot) {
                        final details = snapshot.data ??
                            {
                              'pageCount': '?',
                              'size': recentFile.file.lengthSync(),
                            };
                        return Text(
                          '${details['pageCount']} pages • '
                          '${details['size']} bytes • PDF: $formattedTime',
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
}
