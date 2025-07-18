import 'package:realstatemanager/domain/repositories/storage_repository.dart';

// Use case for uploading an incident photo
// This use case is responsible for uploading an incident photo to the storage
// It takes the file path and file name as input and returns the file ID
class UploadIncidentPhotoUseCase {
  final StorageRepository repository;

  UploadIncidentPhotoUseCase(this.repository);

  // Uploads a single photo for an incident
  // Returns the file ID from Appwrite Storage
  Future<String> call({
    required String filePath,
    required String fileName,
  }) {
    return repository.uploadFile(filePath, fileName);
  }

  // Uploads multiple photos for an incident
  // Returns a list of file IDs from Appwrite Storage
  Future<List<String>> uploadMultiple({required List<String> filePaths}) async {
    final List<String> fileIds = [];
    
    for (int i = 0; i < filePaths.length; i++) {
      final filePath = filePaths[i];
      // Generate a unique file name for each photo
      // final fileName = 'incident_photo_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
      final fileName = '$i.jpg';
      final fileId = await call(filePath: filePath, fileName: fileName);
      fileIds.add(fileId);
    }
    
    return fileIds;
  }
}
