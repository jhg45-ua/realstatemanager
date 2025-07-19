import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/domain/usecases/usecases.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';

final createApartmentUseCaseProvider = Provider<CreateApartmentUseCase>((ref) {
  final repository = ref.watch(dbRepositoryProvider);
  return CreateApartmentUseCase(repository);
});

final addApartmentProvider = FutureProvider.family<String, Apartment>((ref, apartment) async {
  final usecase = ref.watch(createApartmentUseCaseProvider);
  return await usecase(
    apartmentId: apartment.apartmentId,
    nickname: apartment.nickname,
    address: apartment.address,
    ownerId: apartment.ownerId,
    rentType: apartment.rentType.toString().split('.').last,
  );
});

final getAllApartmentsUseCaseProvider = Provider<GetAllApartmentsUseCase>((ref) {
  final repository = ref.watch(dbRepositoryProvider);
  return GetAllApartmentsUseCase(repository);
});

final getAllApartmentsProvider = FutureProvider<List<Apartment>>((ref) async {
  final usecase = ref.watch(getAllApartmentsUseCaseProvider);
  return await usecase();
});

// New provider that gets apartments for the current user session
// This provider automatically refreshes when the current user changes
final getCurrentUserApartmentsProvider = FutureProvider<List<Apartment>>((ref) async {
  // Watch the current user to trigger refresh when user changes
  final currentUserAsync = ref.watch(getCurrentUserProvider);
  
  // Wait for the current user to be available
  final userData = await currentUserAsync.when(
    data: (data) => Future.value(data),
    loading: () => ref.read(getCurrentUserProvider.future),
    error: (error, stack) => Future.error(error, stack),
  );
  final userId = userData['id'] as String;
  
  // Get apartments for this user
  final usecase = ref.watch(getApartmentsByOwnerUseCaseProvider);
  return await usecase(userId);
});

final getApartmentsByOwnerUseCaseProvider = Provider<GetApartmentsByOwnerUseCase>((ref) {
  final repository = ref.watch(dbRepositoryProvider);
  return GetApartmentsByOwnerUseCase(repository);
});

final getApartmentsByOwnerProvider = FutureProvider.family<List<Apartment>, String>((ref, ownerId) async {
  final usecase = ref.watch(getApartmentsByOwnerUseCaseProvider);
  return await usecase(ownerId);
});

final getApartmentByIdUseCaseProvider = Provider<GetApartmentByIdUseCase>((ref) {
  final repository = ref.watch(dbRepositoryProvider);
  return GetApartmentByIdUseCase(repository);
});

final getApartmentByIdProvider = FutureProvider.family<Apartment, String>((ref, apartmentId) async {
  final usecase = ref.watch(getApartmentByIdUseCaseProvider);
  return await usecase(apartmentId);
});
