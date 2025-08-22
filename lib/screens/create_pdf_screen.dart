// import 'dart:typed_data';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:intl/intl.dart';
// import 'package:photo_manager/photo_manager.dart';
// import 'package:intl/intl.dart';

// class CreatePdfScreen extends StatefulWidget {
//   @override
//   _CreatePdfScreenState createState() => _CreatePdfScreenState();
// }

// class _CreatePdfScreenState extends State<CreatePdfScreen> {
//   final List<AssetEntity> _galleryImages = [];
//   final List<File> _capturedImages = [];
//   final ImagePicker _picker = ImagePicker();
//   final ScrollController _scrollController = ScrollController();

//   String selectedGroup = 'all'; // Add at top of State

//   int _currentPage = 0;
//   final int _pageSize = 60;
//   bool _isLoadingMore = false;
//   bool _isMarkAll = false;
//   AssetPathEntity? _mainAlbum;
//   final Set<AssetEntity> _selectedImages = {};
//   List<AssetPathEntity> _albums = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadGalleryImages();
//     _scrollController.addListener(() {
//       if (_scrollController.position.pixels >=
//           _scrollController.position.maxScrollExtent - 300) {
//         _loadMoreImages();
//       }
//     });
//   }

//   Future<void> _loadGalleryImages() async {
//     final PermissionState result = await PhotoManager.requestPermissionExtend();

//     if (!result.isAuth) {
//       PhotoManager.openSetting();
//       return;
//     }

//     final albums = await PhotoManager.getAssetPathList(
//       type: RequestType.image,
//       hasAll: true,
//     );

//     _albums = albums;

//     if (albums.isNotEmpty) {
//       _mainAlbum = albums.first;
//       _galleryImages.clear();
//       _currentPage = 0;
//       await _loadMoreImages();
//     }
//   }

//   Future<void> _loadMoreImages() async {
//     if (_isLoadingMore || _mainAlbum == null) return;
//     _isLoadingMore = true;

//     final newItems = await _mainAlbum!.getAssetListPaged(
//       page: _currentPage,
//       size: _pageSize,
//     );

//     if (newItems.isNotEmpty) {
//       setState(() {
//         _galleryImages.addAll(newItems);
//         _currentPage++;
//       });
//     }

//     _isLoadingMore = false;
//   }

//   void _toggleSelect(AssetEntity image) {
//     setState(() {
//       if (_selectedImages.contains(image)) {
//         _selectedImages.remove(image);
//       } else {
//         _selectedImages.add(image);
//       }
//     });
//   }

//   void _markAllImages() {
//     setState(() {
//       if (_isMarkAll) {
//         _selectedImages.clear();
//       } else {
//         _selectedImages.clear();
//         _selectedImages.addAll(_galleryImages);
//       }
//       _isMarkAll = !_isMarkAll;
//     });
//   }

//   // void _sortImages() {
//   //   setState(() => _galleryImages.sort((a, b) => a.id.compareTo(b.id)));
//   // }

//   Future<void> _pickImageFromCamera() async {
//     final XFile? file = await _picker.pickImage(source: ImageSource.camera);
//     if (file != null) {
//       final AssetEntity? capturedEntity =
//           await PhotoManager.editor.saveImageWithPath(file.path);
//       if (capturedEntity != null) {
//         setState(() {
//           _galleryImages.insert(0, capturedEntity);
//         });
//         // Optional: you can trigger reload here if needed
//       }
//     }
//   }

//   void _showAlbumListDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text("Albums"),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: ListView.builder(
//             shrinkWrap: true,
//             itemCount: _albums.length,
//             itemBuilder: (context, index) {
//               final album = _albums[index];
//               return ListTile(
//                 title: Text(album.name),
//                 onTap: () async {
//                   Navigator.of(context).pop();
//                   _mainAlbum = album;
//                   _galleryImages.clear();
//                   _currentPage = 0;
//                   _loadMoreImages();
//                 },
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   // void _showSortOption() {
//   //   showModalBottomSheet(
//   //     context: context,
//   //     builder: (context) {
//   //       return Column(
//   //         mainAxisSize: MainAxisSize.min,
//   //         children: [
//   //           Padding(
//   //             padding: const EdgeInsets.all(16.0),
//   //             child: Text("Group by",
//   //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//   //           ),
//   //           ListTile(
//   //             leading:
//   //                 Radio(value: 'all', groupValue: 'all', onChanged: (_) {}),
//   //             title: Text("All Images"),
//   //             onTap: () {},
//   //           ),
//   //           ListTile(
//   //             leading:
//   //                 Radio(value: 'date', groupValue: 'all', onChanged: (_) {}),
//   //             title: Text("Albums"),
//   //             onTap: () {},
//   //           ),
//   //         ],
//   //       );
//   //     },
//   //   );
//   // }

//   Widget _buildCapturedImages() {
//     if (_capturedImages.isEmpty) return SizedBox.shrink();
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: EdgeInsets.all(12),
//           child: Text("Captured Images",
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//         ),
//         GridView.builder(
//           physics: NeverScrollableScrollPhysics(),
//           shrinkWrap: true,
//           itemCount: _capturedImages.length,
//           padding: EdgeInsets.symmetric(horizontal: 12),
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 3,
//             crossAxisSpacing: 8,
//             mainAxisSpacing: 8,
//             childAspectRatio: 1, // square tiles
//           ),
//           itemBuilder: (_, index) {
//             return ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: Container(
//                 color: Colors.grey.shade200,
//                 child: Image.file(
//                   _capturedImages[index],
//                   fit: BoxFit.cover,
//                   width: double.infinity,
//                   height: double.infinity,
//                 ),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildGalleryGrid() {
//     List<Widget> grouped = [];
//     if (selectedGroup == 'date') {
//       final groupedByDate = <String, List<AssetEntity>>{};
//       for (var asset in _galleryImages) {
//         final date = asset.createDateTime;
//         final key = DateFormat('yyyy-MM-dd').format(date);
//         groupedByDate.putIfAbsent(key, () => []).add(asset);
//       }
//       groupedByDate.forEach((date, assets) {
//         grouped.add(Padding(
//           padding: const EdgeInsets.all(12),
//           child: Text(date, style: TextStyle(fontWeight: FontWeight.bold)),
//         ));
//         grouped.add(GridView.builder(
//           physics: NeverScrollableScrollPhysics(),
//           shrinkWrap: true,
//           itemCount: assets.length,
//           padding: EdgeInsets.symmetric(horizontal: 12),
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 3,
//             mainAxisSpacing: 8,
//             crossAxisSpacing: 8,
//             childAspectRatio: 1,
//           ),
//           itemBuilder: (_, index) {
//             final image = assets[index];
//             return _buildThumbnail(image);
//           },
//         ));
//       });
//     } else {
//       grouped.add(GridView.builder(
//         physics: NeverScrollableScrollPhysics(),
//         shrinkWrap: true,
//         itemCount: _galleryImages.length,
//         padding: EdgeInsets.symmetric(horizontal: 12),
//         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 3,
//           mainAxisSpacing: 8,
//           crossAxisSpacing: 8,
//           childAspectRatio: 1,
//         ),
//         itemBuilder: (_, index) {
//           final image = _galleryImages[index];
//           return _buildThumbnail(image);
//         },
//       ));
//     }

//     return Column(children: grouped);
//   }

//   Widget _buildThumbnail(AssetEntity image) {
//     final isSelected = _selectedImages.contains(image);
//     return FutureBuilder<Uint8List?>(
//       future: image.thumbnailDataWithSize(ThumbnailSize(150, 150)),
//       builder: (context, snapshot) {
//         final bytes = snapshot.data;
//         if (bytes == null) return Container(color: Colors.grey.shade200);
//         return GestureDetector(
//           onTap: () => _toggleSelect(image),
//           child: Stack(
//             children: [
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(8),
//                 child: Container(
//                   color: Colors.grey.shade200,
//                   child: Image.memory(bytes,
//                       fit: BoxFit.cover,
//                       width: double.infinity,
//                       height: double.infinity),
//                 ),
//               ),
//               if (isSelected)
//                 Positioned(
//                   top: 4,
//                   right: 4,
//                   child: Icon(Icons.check_circle, color: Colors.blueAccent),
//                 ),
//             ],
//           ),
//         );
//       },
//     );
//   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text("All Images"),
// //         leading: BackButton(),
// //         actions: [
// //           IconButton(
// //             icon: Icon(Icons.camera_alt),
// //             tooltip: "Add from Camera",
// //             onPressed: _pickImageFromCamera,
// //           ),
// //           IconButton(
// //             icon: Icon(
// //               _isMarkAll ? Icons.check_box : Icons.check_box_outline_blank,
// //             ),
// //             tooltip: "Mark All",
// //             onPressed: _markAllImages,
// //           ),
// //           Builder(
// //             builder: (buttonContext) {
// //               return IconButton(
// //                 icon: Icon(Icons.sort),
// //                 tooltip: "Sort",
// //                 onPressed: () async {
// //                   final RenderBox button =
// //                       buttonContext.findRenderObject() as RenderBox;
// //                   final Offset offset = button.localToGlobal(Offset.zero);

// //                   final result = await showMenu<String>(
// //                     context: buttonContext,
// //                     position: RelativeRect.fromLTRB(
// //                       offset.dx,
// //                       offset.dy + button.size.height,
// //                       offset.dx + 1,
// //                       offset.dy + button.size.height + 1,
// //                     ),
// //                     items: [
// //                       PopupMenuItem<String>(
// //                         enabled: false,
// //                         child: Text("Group by",
// //                             style: TextStyle(fontWeight: FontWeight.bold)),
// //                       ),
// //                       PopupMenuItem<String>(
// //                         value: "all",
// //                         child: Row(
// //                           children: [
// //                             Radio(
// //                                 value: "all",
// //                                 groupValue: selectedGroup,
// //                                 onChanged: (_) {}),
// //                             SizedBox(width: 8),
// //                             Text("All images"),
// //                           ],
// //                         ),
// //                       ),
// //                       PopupMenuItem<String>(
// //                         value: "date",
// //                         child: Row(
// //                           children: [
// //                             Radio(
// //                                 value: "date",
// //                                 groupValue: selectedGroup,
// //                                 onChanged: (_) {}),
// //                             SizedBox(width: 8),
// //                             Text("Date"),
// //                           ],
// //                         ),
// //                       ),
// //                       PopupMenuItem<String>(
// //                         value: "albums",
// //                         child: Row(
// //                           children: [
// //                             Radio(
// //                                 value: "albums",
// //                                 groupValue: selectedGroup,
// //                                 onChanged: (_) {}),
// //                             SizedBox(width: 8),
// //                             Text("Albums"),
// //                           ],
// //                         ),
// //                       ),
// //                     ],
// //                   );

// //                   if (result != null) {
// //                     setState(() {
// //                       selectedGroup = result;
// //                     });
// //                     // TODO: Apply sort logic
// //                   }
// //                 },
// //               );
// //             },
// //           ),
// //         ],
// //       ),
// //       body: Column(
// //         children: [
// //           Expanded(
// //             child: ListView(
// //               controller: _scrollController,
// //               children: [
// //                 _buildCapturedImages(),
// //                 Padding(
// //                   padding: EdgeInsets.all(12),
// //                   child: Text("Gallery Images",
// //                       style:
// //                           TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
// //                 ),
// //                 GridView.builder(
// //                   physics: NeverScrollableScrollPhysics(),
// //                   shrinkWrap: true,
// //                   itemCount: _galleryImages.length,
// //                   padding: EdgeInsets.symmetric(horizontal: 12),
// //                   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
// //                     crossAxisCount: 3,
// //                     mainAxisSpacing: 8,
// //                     crossAxisSpacing: 8,
// //                     childAspectRatio: 1,
// //                   ),
// //                   itemBuilder: (_, index) {
// //                     final image = _galleryImages[index];
// //                     return FutureBuilder<Uint8List?>(
// //                       future:
// //                           image.thumbnailDataWithSize(ThumbnailSize(150, 150)),
// //                       builder: (context, snapshot) {
// //                         final bytes = snapshot.data;
// //                         if (bytes == null)
// //                           return Container(color: Colors.grey.shade200);
// //                         final isSelected = _selectedImages.contains(image);
// //                         return GestureDetector(
// //                           onTap: () => _toggleSelect(image),
// //                           child: Stack(
// //                             children: [
// //                               ClipRRect(
// //                                 borderRadius: BorderRadius.circular(8),
// //                                 child: Container(
// //                                   color: Colors.grey.shade200,
// //                                   child: Image.memory(bytes,
// //                                       fit: BoxFit.cover,
// //                                       width: double.infinity,
// //                                       height: double.infinity),
// //                                 ),
// //                               ),
// //                               if (isSelected)
// //                                 Positioned(
// //                                   top: 4,
// //                                   right: 4,
// //                                   child: Icon(Icons.check_circle,
// //                                       color: Colors.blueAccent),
// //                                 ),
// //                             ],
// //                           ),
// //                         );
// //                       },
// //                     );
// //                   },
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("All Images"),
//         leading: BackButton(),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.camera_alt),
//             tooltip: "Add from Camera",
//             onPressed: _pickImageFromCamera,
//           ),
//           IconButton(
//             icon: Icon(
//               _isMarkAll ? Icons.check_box : Icons.check_box_outline_blank,
//             ),
//             tooltip: "Mark All",
//             onPressed: _markAllImages,
//           ),
//           PopupMenuButton<String>(
//             icon: Icon(Icons.sort),
//             onSelected: (value) {
//               setState(() => selectedGroup = value);
//               if (value == 'albums') {
//                 _showAlbumListDialog();
//               }
//             },
//             itemBuilder: (context) => [
//               PopupMenuItem(
//                 enabled: false,
//                 child: Text("Group by",
//                     style: TextStyle(fontWeight: FontWeight.bold)),
//               ),
//               PopupMenuItem(value: "all", child: Text("All Images")),
//               PopupMenuItem(value: "date", child: Text("Date")),
//               PopupMenuItem(value: "albums", child: Text("Albums")),
//             ],
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: ListView(
//               controller: _scrollController,
//               children: [
//                 _buildCapturedImages(),
//                 _buildGalleryGrid(),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:intl/intl.dart';

class CreatePdfScreen extends StatefulWidget {
  @override
  _CreatePdfScreenState createState() => _CreatePdfScreenState();
}

class _CreatePdfScreenState extends State<CreatePdfScreen> {
  final List<AssetEntity> _galleryImages = [];
  final List<File> _capturedImages = [];
  final ImagePicker _picker = ImagePicker();
  final ScrollController _scrollController = ScrollController();

  String selectedGroup = 'all';
  int _currentPage = 0;
  final int _pageSize = 60;
  bool _isLoadingMore = false;
  bool _isMarkAll = false;
  AssetPathEntity? _mainAlbum;
  final Set<AssetEntity> _selectedImages = {};
  List<AssetPathEntity> _albums = [];

  @override
  void initState() {
    super.initState();
    _loadGalleryImages();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 300) {
        _loadMoreImages();
      }
    });
  }

  Future<void> _loadGalleryImages() async {
    final PermissionState result = await PhotoManager.requestPermissionExtend();
    if (!result.isAuth) {
      PhotoManager.openSetting();
      return;
    }

    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      hasAll: true,
    );

    _albums = albums;

    if (albums.isNotEmpty) {
      _mainAlbum = albums.first;
      _galleryImages.clear();
      _currentPage = 0;
      await _loadMoreImages();
    }
  }

  Future<void> _loadMoreImages() async {
    if (_isLoadingMore || _mainAlbum == null) return;
    _isLoadingMore = true;

    final newItems = await _mainAlbum!.getAssetListPaged(
      page: _currentPage,
      size: _pageSize,
    );

    if (newItems.isNotEmpty) {
      setState(() {
        _galleryImages.addAll(newItems);
        _currentPage++;
      });
    }

    _isLoadingMore = false;
  }

  void _toggleSelect(AssetEntity image) {
    setState(() {
      if (_selectedImages.contains(image)) {
        _selectedImages.remove(image);
      } else {
        _selectedImages.add(image);
      }
    });
  }

  void _markAllImages() {
    setState(() {
      if (_isMarkAll) {
        _selectedImages.clear();
      } else {
        _selectedImages.clear();
        _selectedImages.addAll(_galleryImages);
      }
      _isMarkAll = !_isMarkAll;
    });
  }

  Future<void> _pickImageFromCamera() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.camera);
    if (file != null) {
      final AssetEntity? capturedEntity =
          await PhotoManager.editor.saveImageWithPath(file.path);
      if (capturedEntity != null) {
        setState(() {
          _galleryImages.insert(0, capturedEntity);
        });
      }
    }
  }

  void _showAlbumListDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Albums"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _albums.length,
            itemBuilder: (context, index) {
              final album = _albums[index];
              return ListTile(
                title: Text(album.name),
                onTap: () async {
                  Navigator.of(context).pop();
                  _mainAlbum = album;
                  _galleryImages.clear();
                  _currentPage = 0;
                  await _loadMoreImages();
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCapturedImages() {
    if (_capturedImages.isEmpty) return SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.all(12),
          child: Text("Captured Images",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        GridView.builder(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: _capturedImages.length,
          padding: EdgeInsets.symmetric(horizontal: 12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemBuilder: (_, index) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                color: Colors.grey.shade200,
                child: Image.file(
                  _capturedImages[index],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildGalleryGrid() {
    List<Widget> grouped = [];

    if (selectedGroup == 'date') {
      final groupedByDate = <String, List<AssetEntity>>{};
      for (var asset in _galleryImages) {
        final date = asset.createDateTime;
        final key = DateFormat.yMMMMd().format(date);
        groupedByDate.putIfAbsent(key, () => []).add(asset);
      }

      groupedByDate.forEach((date, assets) {
        grouped.add(Padding(
          padding: const EdgeInsets.all(12),
          child: Text(date, style: TextStyle(fontWeight: FontWeight.bold)),
        ));
        grouped.add(GridView.builder(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: assets.length,
          padding: EdgeInsets.symmetric(horizontal: 12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemBuilder: (_, index) {
            final image = assets[index];
            return _buildThumbnail(image);
          },
        ));
      });
    } else {
      grouped.add(Padding(
        padding: EdgeInsets.all(12),
        child: Text("Gallery Images",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ));
      grouped.add(GridView.builder(
        physics: NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: _galleryImages.length,
        padding: EdgeInsets.symmetric(horizontal: 12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1,
        ),
        itemBuilder: (_, index) {
          final image = _galleryImages[index];
          return _buildThumbnail(image);
        },
      ));
    }

    return Column(children: grouped);
  }

  Widget _buildThumbnail(AssetEntity image) {
    final isSelected = _selectedImages.contains(image);
    return FutureBuilder<Uint8List?>(
      future: image.thumbnailDataWithSize(ThumbnailSize(150, 150)),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) return Container(color: Colors.grey.shade200);
        return GestureDetector(
          onTap: () => _toggleSelect(image),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  color: Colors.grey.shade200,
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
              if (isSelected)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Icon(Icons.check_circle, color: Colors.blueAccent),
                ),
            ],
          ),
        );
      },
    );
  }

  void _goToPdfPreview() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text("Image to PDF"),
            leading: BackButton(),
            actions: [
              IconButton(onPressed: () {}, icon: Icon(Icons.grid_view)),
              IconButton(onPressed: () {}, icon: Icon(Icons.sort)),
              IconButton(onPressed: () {}, icon: Icon(Icons.remove_circle)),
            ],
          ),
          body: Center(child: Text("PDF Preview - coming soon")),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("All Images"),
        leading: BackButton(),
        actions: [
          IconButton(
            icon: Icon(Icons.camera_alt),
            tooltip: "Add from Camera",
            onPressed: _pickImageFromCamera,
          ),
          IconButton(
            icon: Icon(
              _isMarkAll ? Icons.check_box : Icons.check_box_outline_blank,
            ),
            tooltip: "Mark All",
            onPressed: _markAllImages,
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.sort),
            onSelected: (value) {
              setState(() => selectedGroup = value);
              if (value == 'albums') {
                _showAlbumListDialog();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                enabled: false,
                child: Text("Group by",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              PopupMenuItem(value: "all", child: Text("All Images")),
              PopupMenuItem(value: "date", child: Text("Date")),
              PopupMenuItem(value: "albums", child: Text("Albums")),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  children: [
                    _buildCapturedImages(),
                    _buildGalleryGrid(),
                  ],
                ),
              ),
            ],
          ),
          if (_selectedImages.isNotEmpty)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: ElevatedButton(
                onPressed: _goToPdfPreview,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.blueAccent,
                ),
                child: Text("Next (${_selectedImages.length})",
                    style: TextStyle(fontSize: 16)),
              ),
            ),
        ],
      ),
    );
  }
}
