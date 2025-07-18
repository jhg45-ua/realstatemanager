import 'package:realstatemanager/domain/repositories/storage_repository.dart';

// Use case for deleting a file
// This use case is responsible for deleting a file from the storage
// It takes the file ID as input and returns the deleted file data
class DeleteFileUseCase {
  final StorageRepository repository;

  DeleteFileUseCase(this.repository);

  // Deletes a file from storage using its ID
  // Returns the deleted file data
  Future<void> call({required String fileId}) {
    return repository.deleteFile(fileId);
  }
}
