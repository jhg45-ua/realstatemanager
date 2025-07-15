/// Storage repository interface for managing file uploads and downloads
/// Defines the contract for all storage-related functionality in the application
abstract class StorageRepository {
  /// Uploads a file to the storage and returns the file ID
  Future<String> uploadFile(String filePath, String fileName);
  
  /// Downloads a file from the storage using its ID
  Future<String> downloadFile(String fileId);
  
  /// Deletes a file from the storage using its ID
  Future<void> deleteFile(String fileId);
  
  /// Gets the download URL for a file using its ID
  Future<String> getFileUrl(String fileId);
}
