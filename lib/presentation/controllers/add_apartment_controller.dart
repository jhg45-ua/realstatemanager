import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/presentation/providers/apartments_provider.dart';

class AddApartmentState {
  final bool isSubmitting;
  final String? errorMessage;

  AddApartmentState({
    this.isSubmitting = false,
    this.errorMessage,
  });

  AddApartmentState copyWith({
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return AddApartmentState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }
}

class AddApartmentController extends StateNotifier<AddApartmentState> {
  final Ref ref;

  AddApartmentController(this.ref) : super(AddApartmentState());

  Future<void> submitApartment(Apartment apartment) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      await ref.read(addApartmentProvider(apartment).future);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    } finally {
      state = state.copyWith(isSubmitting: false);
    }
  }
}

final addApartmentControllerProvider =
    StateNotifierProvider<AddApartmentController, AddApartmentState>((ref) {
  return AddApartmentController(ref);
});
