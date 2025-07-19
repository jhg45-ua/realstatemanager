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

  // Uploads a file to the storage
  @override
  Future<String> uploadFile(String filePath, String fileName) => _execute('uploadFile', () async {
    final result = await storage.createFile(
      bucketId: AppwriteConstants.incidentsImagesId,
      fileId: ID.unique(),
      file: InputFile.fromPath(path: filePath, filename: fileName),
    );
    return result.$id;
  });

  // Gets the URL of a file from the storage
  @override
  Future<String> getFileUrl(String fileId) => _execute('getFileUrl', () async {
    // Construct the direct URL for the image using AppwriteConstants
    // Format: https://[endpoint]/storage/buckets/[bucketId]/files/[fileId]/view?project=[projectId]
    final url = '${AppwriteConstants.endpoint}/storage/buckets/${AppwriteConstants.incidentsImagesId}/files/$fileId/view?project=${AppwriteConstants.projectId}';
    _logger.info('[STORAGE] File URL: $url');
    return url;
  });

  // Deletes a file from the storage
  @override
  Future<void> deleteFile(String fileId) => _execute('deleteFile', () async {
    await storage.deleteFile(
      bucketId: AppwriteConstants.incidentsImagesId,
      fileId: fileId,
    );
  });
}