import 'package:realstatemanager/domain/repositories/storage_repository.dart';
import 'package:logging/logging.dart';
import 'package:realstatemanager/confg/logging_config.dart';

class UploadIncidentPhotoUseCase {
  static final Logger _logger = LoggingConfig.getLogger('UploadIncidentPhotoUseCase');
  final StorageRepository _storageRepository;

  UploadIncidentPhotoUseCase(this._storageRepository);

  /// Uploads a single photo for an incident
  /// Returns the file ID from Appwrite Storage
  Future<String> call({
    required String filePath,
    required String fileName,
  }) async {
    _logger.info('Uploading incident photo: $fileName');
    
    try {
      final fileId = await _storageRepository.uploadFile(filePath, fileName);
      _logger.info('Photo uploaded successfully with ID: $fileId');
      return fileId;
    } catch (e, stack) {
      _logger.severe('Error uploading photo: $e', e, stack);
      rethrow;
    }
  }

  /// Uploads multiple photos for an incident
  /// Returns a list of file IDs from Appwrite Storage
  Future<List<String>> uploadMultiple({
    required List<String> filePaths,
  }) async {
    _logger.info('Uploading ${filePaths.length} incident photos');
    
    try {
      final List<String> fileIds = [];
      
      for (int i = 0; i < filePaths.length; i++) {
        final filePath = filePaths[i];
        final fileName = 'incident_photo_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        final fileId = await call(filePath: filePath, fileName: fileName);
        fileIds.add(fileId);
      }
      
      _logger.info('All photos uploaded successfully. Total: ${fileIds.length}');
      return fileIds;
    } catch (e, stack) {
      _logger.severe('Error uploading multiple photos: $e', e, stack);
      rethrow;
    }
  }
}
