# ao_print_esp

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_manager/photo_manager.dart';

import 'library_item.dart';

class LibraryView extends StatefulWidget {
  const LibraryView({super.key, this.scrollCtr});
  final ScrollController? scrollCtr;

  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<LibraryView> {
  List<Widget> _mediaList = [];
  List<LibraryItem> _media = [];
  int currentPage = 0;
  int? lastPage;

  @override
  void initState() {
    super.initState();
    _fetchNewMedia();
  }

  Widget _buildGridItem(LibraryItem item, int index) {
    return FutureBuilder(
      future: item.asset.thumbnailDataWithSize(
        const ThumbnailSize(200, 200),
      ), //resolution of thumbnail
      builder: (
        BuildContext context,
        AsyncSnapshot<Uint8List?> snapshot,
      ) {
        if (snapshot.connectionState == ConnectionState.done) {
          return Container(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.memory(
                    snapshot.data!,
                    fit: BoxFit.cover,
                  ),
                )
              ],
            ),
          );
        }
        return Container();
      },
    );
  }

  _handleScrollEvent(ScrollNotification scroll) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent > 0.33) {
      if (currentPage != lastPage) {
        _fetchNewMedia();
      }
    }
  }

  _fetchNewMedia() async {
    lastPage = currentPage;
    final PermissionState _ps = await PhotoManager.requestPermissionExtend();
    if (_ps.isAuth) {
      // success
//load the album list
      List<AssetPathEntity> albums =
          await PhotoManager.getAssetPathList(onlyAll: true, hasAll: true);
      List<AssetEntity> media = await albums[0]
          .getAssetListPaged(size: 60, page: currentPage); //preloading files
      List<LibraryItem> items =
          media.map((e) => LibraryItem(e, false, 0)).toList();
      setState(() {
        _media = [..._media, ...items];
        currentPage++;
      });
    } else {
      PhotoManager.openSetting();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scroll) {
          _handleScrollEvent(scroll);
          return false;
        },
        child: GridView.builder(
          controller: widget.scrollCtr,
          itemCount: _media.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 5.h,
            crossAxisSpacing: 5.w,
          ),
          itemBuilder: (BuildContext context, int index) {
            return _buildGridItem(_media[index], index);
            //  _mediaList[index];
          },
        ),
      ),
    );
  }
}
