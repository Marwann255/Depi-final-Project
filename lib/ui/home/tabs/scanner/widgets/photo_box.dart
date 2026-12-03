import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';

class PhotoBox extends StatelessWidget {
  const PhotoBox({super.key, this.photoPath});

  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 260,
        color: colors.surfaceCard,
        child: photoPath == null
            ? Center(
                child: Text(
                  'Take a photo of an object to identify it',
                  style: TextStyle(color: colors.textSecondary),
                ),
              )
            : Image.file(
                File(photoPath!),
                fit: BoxFit.cover,
                width: double.infinity,
              ),
      ),
    );
  }
}
