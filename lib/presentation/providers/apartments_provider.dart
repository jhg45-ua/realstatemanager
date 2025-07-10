import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/domain/usecases/usecases.dart';
import 'package:realstatemanager/presentation/providers/db_provider.dart';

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
