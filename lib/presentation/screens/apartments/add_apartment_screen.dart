import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:appwrite/appwrite.dart';

import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/presentation/controllers/controllers.dart';
import 'package:realstatemanager/presentation/providers/auth_provider.dart';
import 'package:realstatemanager/presentation/providers/db_provider.dart';

// Add apartment screen that allows users to add an apartment
// Provides a form-based interface for adding an apartment
class AddApartmentScreen extends ConsumerWidget {
  static const String name = 'add_apartment_screen';
  const AddApartmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = GlobalKey<FormState>();
    final nicknameController = TextEditingController();
    final addressController = TextEditingController();
    RentType? selectedRentType;

    final addApartmentState = ref.watch(addApartmentControllerProvider);
    final addApartmentController = ref.read(addApartmentControllerProvider.notifier);

    // Submit the apartment data
    void submit(String ownerId) {
      if (!formKey.currentState!.validate() || selectedRentType == null) return;
      final apartment = Apartment(
        apartmentId: ID.unique(),
        nickname: nicknameController.text.trim(),
        address: addressController.text.trim(),
        rentType: selectedRentType!,
        ownerId: ownerId,
      );
      addApartmentController.submitApartment(apartment);
    }

    // Build the screen
    return ref.watch(getCurrentUserProvider).when(
      data: (currentUser) {
        if (currentUser.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.go('/login');
          });
          return const SizedBox.shrink();
        }
        final userId = currentUser['id'] as String;
        return ref.watch(getOwnerByIdProvider(userId)).when(
          data: (ownerData) {
            final ownerId = ownerData['\$id'] as String;
            return Scaffold(
              appBar: AppBar(title: const Text('Añadir Apartamento')),
              body: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: nicknameController,
                        decoration: const InputDecoration(labelText: 'Apodo'),
                        validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: addressController,
                        decoration: const InputDecoration(labelText: 'Dirección'),
                        validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<RentType>(
                        value: selectedRentType,
                        decoration: const InputDecoration(labelText: 'Tipo de alquiler'),
                        items: const [
                          DropdownMenuItem(
                            value: RentType.longStay,
                            child: Text('Larga estancia'),
                          ),
                          DropdownMenuItem(
                            value: RentType.shortStay,
                            child: Text('Corta estancia'),
                          ),
                          DropdownMenuItem(
                            value: RentType.temporal,
                            child: Text('Temporal'),
                          ),
                          DropdownMenuItem(
                            value: RentType.vacation,
                            child: Text('Vacacional'),
                          ),
                          DropdownMenuItem(
                            value: RentType.other,
                            child: Text('Otro'),
                          ),
                        ],
                        onChanged: (value) => selectedRentType = value,
                        validator: (value) => value == null ? 'Selecciona un tipo' : null,
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: addApartmentState.isSubmitting ? null : () => submit(ownerId),
                          child: addApartmentState.isSubmitting
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('Añadir Apartamento'),
                        ),
                      ),
                      if (addApartmentState.errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 16.0),
                          child: Text(
                            addApartmentState.errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
          loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (e, _) => Scaffold(body: Center(child: Text('Error obteniendo owner: $e'))),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error obteniendo usuario: $e'))),
    );
  }
}
