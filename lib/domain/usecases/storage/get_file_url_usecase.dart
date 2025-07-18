import 'package:realstatemanager/domain/repositories/storage_repository.dart';

// Use case for getting a file URL
// This use case is responsible for getting a file URL from the storage
// It takes the file ID as input and returns the file URL
class GetFileUrlUseCase {
  final StorageRepository repository;

  GetFileUrlUseCase(this.repository);

  // Gets the URL for viewing a file using its ID
  // Returns the file URL from Appwrite Storage
  Future<String> call({required String fileId}) {
    return repository.getFileUrl(fileId);
  }
}
