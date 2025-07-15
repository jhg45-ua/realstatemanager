import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';

class IncidentPhotoWidget extends ConsumerWidget {
  final String? imageID;
  final double size;
  final BorderRadius? borderRadius;

  const IncidentPhotoWidget({
    super.key,
    this.imageID,
    this.size = 80.0,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (imageID == null || imageID!.isEmpty) {
      return _buildPlaceholder();
    }

    return FutureBuilder<String>(
      future: _getPhotoUrl(ref, imageID!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingWidget();
        }
        
        if (snapshot.hasError || !snapshot.hasData) {
          return _buildErrorWidget();
        }

        return _buildPhotoWidget(snapshot.data!);
      },
    );
  }

  Future<String> _getPhotoUrl(WidgetRef ref, String imageID) async {
    try {
      final storageRepository = ref.read(storageRepositoryProvider);
      return await storageRepository.downloadFile(imageID);
    } catch (e) {
      throw Exception('Error getting photo URL: $e');
    }
  }

  Widget _buildPlaceholder() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.photo_camera_back,
        color: Colors.grey,
        size: 30,
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.red[100],
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.error,
        color: Colors.red,
        size: 30,
      ),
    );
  }

  Widget _buildPhotoWidget(String imageUrl) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(8),
      child: Image.network(
        imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorWidget();
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return _buildLoadingWidget();
        },
      ),
    );
  }
}
