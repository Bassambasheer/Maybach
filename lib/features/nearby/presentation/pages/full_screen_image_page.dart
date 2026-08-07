import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:maybach/features/nearby/domain/entities/nearby_user.dart';

class FullScreenImagePage extends StatelessWidget {
  final NearbyUser user;

  const FullScreenImagePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: GestureDetector(
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity! > 200 || details.primaryVelocity! < -200) {
            Navigator.of(context).pop();
          }
        },
        child: Center(
          child: Hero(
            tag: 'user_image_${user.id}',
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.0,
              child: user.photoPath!.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: user.photoPath!,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                      placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37))),
                      errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.white24),
                    )
                  : (!kIsWeb)
                      ? Image.file(
                          File(user.photoPath!),
                          fit: BoxFit.contain,
                          width: double.infinity,
                          height: double.infinity,
                        )
                      : const Icon(Icons.image, color: Colors.white24, size: 120),
            ),
          ),
        ),
      ),
    );
  }
}
