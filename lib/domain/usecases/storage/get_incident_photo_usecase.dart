import 'package:realstatemanager/domain/repositories/storage_repository.dart';
import 'package:logging/logging.dart';
import 'package:realstatemanager/confg/logging_config.dart';

class GetIncidentPhotoUseCase {
  static final Logger _logger = LoggingConfig.getLogger('GetIncidentPhotoUseCase');
  final StorageRepository _storageRepository;

  GetIncidentPhotoUseCase(this._storageRepository);

  /// Gets the download URL for an incident photo
  /// Returns the URL to access the photo
  Future<String> call({required String fileId}) async {
    _logger.info('Getting incident photo URL for ID: $fileId');
    
    try {
      final url = await _storageRepository.getFileUrl(fileId);
      _logger.info('Photo URL retrieved successfully for ID: $fileId');
      return url;
    } catch (e, stack) {
      _logger.severe('Error getting photo URL: $e', e, stack);
      rethrow;
    }
  }

  /// Downloads an incident photo to local storage
  /// Returns the local file path
  Future<String> downloadPhoto({required String fileId}) async {
    _logger.info('Downloading incident photo for ID: $fileId');
    
    try {
      final filePath = await _storageRepository.downloadFile(fileId);
      _logger.info('Photo downloaded successfully for ID: $fileId');
      return filePath;
    } catch (e, stack) {
      _logger.severe('Error downloading photo: $e', e, stack);
      rethrow;
    }
  }
}
