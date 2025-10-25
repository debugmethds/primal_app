import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:primal_app/ProjectStructure/CustomNavigator.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';

class FullScreenImageView extends StatefulWidget {
  final String? cdnUrl;   // CDN url (optional)
  final String? filePath; // Local file path (optional)

  const FullScreenImageView({
    Key? key,
    this.cdnUrl,
    this.filePath,
  }) : super(key: key);

  @override
  State<FullScreenImageView> createState() => _FullScreenImageViewState();
}

class _FullScreenImageViewState extends State<FullScreenImageView> {
  @override
  Widget build(BuildContext context) {
    final bool useLocalFile = (widget.cdnUrl == null || widget.cdnUrl!.isEmpty);

    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            PhotoView(
              imageProvider: useLocalFile
                  ? FileImage(File(widget.filePath!))
                  : CachedNetworkImageProvider(widget.cdnUrl!) as ImageProvider,
            ),

            // Back Button
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: IconButton(
                  onPressed: () {
                    CustomNavigator.pop();
                  },
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
