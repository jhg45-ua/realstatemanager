import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/presentation/widgets/incident_photo_widget.dart';

class IncidentPhotosWidget extends ConsumerWidget {
  final List<String> imageIDs;
  final double photoSize;
  final int maxPhotosToShow;
  final VoidCallback? onViewAll;

  const IncidentPhotosWidget({
    super.key,
    required this.imageIDs,
    this.photoSize = 80.0,
    this.maxPhotosToShow = 3,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (imageIDs.isEmpty) {
      return const SizedBox.shrink();
    }

    final photosToShow = imageIDs.take(maxPhotosToShow).toList();
    final remainingPhotos = imageIDs.length - photosToShow.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ...photosToShow.map((imageID) => Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: IncidentPhotoWidget(
                  imageID: imageID,
                  size: photoSize,
                ),
              )),
              if (remainingPhotos > 0)
                _buildMorePhotosIndicator(remainingPhotos),
            ],
          ),
        ),
        if (imageIDs.length > maxPhotosToShow && onViewAll != null) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: onViewAll,
            child: Text('Ver todas las fotos (${imageIDs.length})'),
          ),
        ],
      ],
    );
  }

  Widget _buildMorePhotosIndicator(int count) {
    return Container(
      width: photoSize,
      height: photoSize,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          '+$count',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }
}
