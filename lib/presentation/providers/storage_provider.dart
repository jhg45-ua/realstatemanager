import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/confg/appwrite_provider.dart';
import 'package:realstatemanager/data/repositories/storage_repository_impl.dart';
import 'package:realstatemanager/domain/usecases/storage/storage_usecases.dart';

// Storage repository provider
final storageRepositoryProvider = Provider<StorageRepositoryImpl>((ref) {
  final storage = ref.watch(storageProvider);
  return StorageRepositoryImpl(storage);
});

// Storage use cases providers
final uploadIncidentPhotoUseCaseProvider = Provider<UploadIncidentPhotoUseCase>((ref) {
  final storageRepository = ref.watch(storageRepositoryProvider);
  return UploadIncidentPhotoUseCase(storageRepository);
});

final getFileUrlUseCaseProvider = Provider<GetFileUrlUseCase>((ref) {
  final storageRepository = ref.watch(storageRepositoryProvider);
  return GetFileUrlUseCase(storageRepository);
});

final deleteFileUseCaseProvider = Provider<DeleteFileUseCase>((ref) {
  final storageRepository = ref.watch(storageRepositoryProvider);
  return DeleteFileUseCase(storageRepository);
});

// Photo upload state management
enum PhotoUploadState { initial, uploading, success, error }

class PhotoUploadStateNotifier extends StateNotifier<PhotoUploadState> {
  PhotoUploadStateNotifier() : super(PhotoUploadState.initial);

  void setUploading() => state = PhotoUploadState.uploading;
  void setSuccess() => state = PhotoUploadState.success;
  void setError() => state = PhotoUploadState.error;
  void reset() => state = PhotoUploadState.initial;
}

final photoUploadStateProvider = StateNotifierProvider<PhotoUploadStateNotifier, PhotoUploadState>((ref) {
  return PhotoUploadStateNotifier();
});
