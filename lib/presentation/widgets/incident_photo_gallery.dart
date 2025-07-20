import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/presentation/providers/storage_provider.dart';

// Widget that displays a gallery of incident photos
class IncidentPhotoGallery extends ConsumerWidget {
  final List<String> imageIds;

  const IncidentPhotoGallery({
    super.key,
    required this.imageIds,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (imageIds.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fotos de la Incidencia',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: imageIds.length,
            itemBuilder: (context, index) {
              final imageId = imageIds[index];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _PhotoThumbnail(
                  imageId: imageId,
                  onTap: () => _showFullScreenImage(context, ref, imageId),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Shows a full-screen image in a dialog
  void _showFullScreenImage(BuildContext context, WidgetRef ref, String imageId) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          children: [
            Center(
              child: _FullSizePhoto(imageId: imageId),
            ),
            Positioned(
              top: 40,
              right: 10,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget that displays a thumbnail of an incident photo
class _PhotoThumbnail extends ConsumerWidget {
  final String imageId;
  final VoidCallback onTap;

  const _PhotoThumbnail({
    required this.imageId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final getFileUrlUseCase = ref.watch(getFileUrlUseCaseProvider);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: FutureBuilder<String>(
            future: getFileUrlUseCase.call(fileId: imageId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
              
              if (snapshot.hasError) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, color: Colors.red),
                      SizedBox(height: 4),
                      Text(
                        'Error al cargar',
                        style: TextStyle(fontSize: 10, color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }
              
              if (snapshot.hasData) {
                return Stack(
                  children: [
                    Image.network(
                      snapshot.data!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image, color: Colors.grey),
                              SizedBox(height: 4),
                              Text(
                                'Error al cargar imagen',
                                style: TextStyle(fontSize: 8, color: Colors.grey),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    // Overlay to indicate it's tappable
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.zoom_in,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                );
              }
              
              return const Center(
                child: Icon(Icons.photo, color: Colors.grey),
              );
            },
          ),
        ),
      ),
    );
  }
}

// Widget that displays a full-size image in a dialog
class _FullSizePhoto extends ConsumerWidget {
  final String imageId;

  const _FullSizePhoto({
    required this.imageId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final getFileUrlUseCase = ref.watch(getFileUrlUseCaseProvider);

    return FutureBuilder<String>(
      future: getFileUrlUseCase.call(fileId: imageId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: Colors.white,
            ),
          );
        }
        
        if (snapshot.hasError) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: Colors.white, size: 48),
                SizedBox(height: 16),
                Text(
                  'Error al cargar la imagen',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          );
        }
        
        if (snapshot.hasData) {
          return InteractiveViewer(
            panEnabled: false, // Set it to false to prevent panning
            boundaryMargin: const EdgeInsets.all(20),
            minScale: 0.5,
            maxScale: 4.0,
            child: Image.network(
              snapshot.data!,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.broken_image, color: Colors.white, size: 48),
                      SizedBox(height: 16),
                      Text(
                        'No se pudo cargar la imagen',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        }
        
        return const Center(
          child: Icon(Icons.photo, color: Colors.white, size: 48),
        );
      },
    );
  }
}
