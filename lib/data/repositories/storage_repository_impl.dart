import 'package:appwrite/appwrite.dart';
import 'package:logging/logging.dart';
import 'package:realstatemanager/confg/appwrite_provider.dart';
import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/domain/repositories/storage_repository.dart';

class StorageRepositoryImpl implements StorageRepository {
  static final Logger _logger = LoggingConfig.getLogger('StorageRepositoryImpl');
  final Storage storage;

  StorageRepositoryImpl(this.storage);

  // ==================== CORE STORAGE OPERATIONS ====================
  Future<T> _execute<T>(String operationName, Future<T> Function() storageOperation) async {
    try {
      _logger.info('[STORAGE] Starting operation: $operationName');
      final result = await storageOperation();
      _logger.info('[STORAGE] Operation "$operationName" completed. Result: '
          '${result is Map || result is List ? '' : result.toString()}');
      return result;
    } catch (e, stack) {
      final errorMsg = e is AppwriteException ? e.message : e.toString();
      _logger.severe('[STORAGE] Error in $operationName: $errorMsg', e, stack);
      throw Exception('Error in $operationName: $errorMsg');
    }
  }

  // ==================== STORAGE OPERATIONS ====================
  @override
  Future<String> uploadFile(String filePath, String fileName) => _execute('uploadFile', () async {
    final result = await storage.createFile(
      bucketId: AppwriteConstants.incidentsImagesId,
      fileId: ID.unique(),
      file: InputFile.fromPath(path: filePath, filename: fileName),
    );
    return result.$id;
  });

  @override
  Future<String> downloadFile(String fileId) => _execute('downloadFile', () async {
    final result = await storage.getFileDownload(
      bucketId: AppwriteConstants.incidentsImagesId,
      fileId: fileId,
    );
    return result.toString(); // Return the file URL or path
  });

  @override
  Future<void> deleteFile(String fileId) => _execute('deleteFile', () async {
    await storage.deleteFile(
      bucketId: AppwriteConstants.incidentsImagesId,
      fileId: fileId,
    );
  });

  @override
  Future<String> getFileUrl(String fileId) => _execute('getFileUrl', () async {
    try {
      final result = await storage.getFileView(
        bucketId: AppwriteConstants.incidentsImagesId,
        fileId: fileId,
      );
      
      String url = result.toString();
      _logger.info('Generated URL: $url');
      
      // Validar que la URL sea válida
      if (url.isEmpty || !url.startsWith('http')) {
        // Fallback: construir URL manualmente
        final endpoint = storage.client.config['endpoint'] ?? '';
        final projectId = storage.client.config['project'] ?? '';
        final manualUrl = '$endpoint/v1/storage/buckets/${AppwriteConstants.incidentsImagesId}/files/$fileId/view?project=$projectId';
        _logger.info('Using manual URL construction: $manualUrl');
        return manualUrl;
      }
      
      return url;
    } catch (e) {
      _logger.severe('Error generating URL for file $fileId: $e');
      // Fallback en caso de error
      final endpoint = storage.client.config['endpoint'] ?? '';
      final projectId = storage.client.config['project'] ?? '';
      final fallbackUrl = '$endpoint/v1/storage/buckets/${AppwriteConstants.incidentsImagesId}/files/$fileId/view?project=$projectId';
      _logger.info('Using fallback URL: $fallbackUrl');
      return fallbackUrl;
    }
  });
}