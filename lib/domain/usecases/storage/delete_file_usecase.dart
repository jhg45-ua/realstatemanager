import 'package:realstatemanager/domain/repositories/storage_repository.dart';

class DeleteFileUseCase {
  final StorageRepository repository;

  DeleteFileUseCase(this.repository);

  /// Deletes a file from storage using its ID
  Future<void> call({required String fileId}) {
    return repository.deleteFile(fileId);
  }
}
