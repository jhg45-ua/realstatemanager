import 'package:realstatemanager/domain/repositories/storage_repository.dart';

class GetFileUrlUseCase {
  final StorageRepository repository;

  GetFileUrlUseCase(this.repository);

  /// Gets the URL for viewing a file using its ID
  /// Returns the file URL from Appwrite Storage
  Future<String> call({required String fileId}) {
    return repository.getFileUrl(fileId);
  }
}
