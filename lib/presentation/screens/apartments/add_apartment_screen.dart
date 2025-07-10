import 'package:appwrite/appwrite.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/presentation/providers/apartments_provider.dart';
import 'package:realstatemanager/presentation/providers/db_provider.dart';
import 'package:realstatemanager/presentation/providers/auth_provider.dart';

class AddApartmentScreen extends ConsumerStatefulWidget {
  static const String name = 'add_apartment_screen';
  const AddApartmentScreen({super.key});

  @override
  ConsumerState<AddApartmentScreen> createState() => _AddApartmentScreenState();
}

class _AddApartmentScreenState extends ConsumerState<AddApartmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _addressController = TextEditingController();
  RentType? _selectedRentType;

  bool _isSubmitting = false;

  @override
  void dispose() {
    _nicknameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _submit(String ownerId) async {
    if (!_formKey.currentState!.validate() || _selectedRentType == null) return;
    setState(() => _isSubmitting = true);
    final apartment = Apartment(
      apartmentId: ID.unique(),
      nickname: _nicknameController.text.trim(),
      address: _addressController.text.trim(),
      rentType: _selectedRentType!,
      ownerId: ownerId,
    );
    try {
      await ref.read(addApartmentProvider(apartment).future);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Apartamento añadido correctamente')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserAsync = ref.watch(getCurrentUserProvider);
    return currentUserAsync.when(
      data: (currentUser) {
        final userId = currentUser['id'] as String;
        final ownerAsync = ref.watch(getOwnerByIdProvider(userId));
        return ownerAsync.when(
          data: (ownerData) {
            final ownerId = ownerData['\$id'] as String;
            return Scaffold(
              appBar: AppBar(title: const Text('Añadir Apartamento')),
              body: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _nicknameController,
                        decoration: const InputDecoration(labelText: 'Apodo'),
                        validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(labelText: 'Dirección'),
                        validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<RentType>(
                        value: _selectedRentType,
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
                        onChanged: (value) => setState(() => _selectedRentType = value),
                        validator: (value) => value == null ? 'Selecciona un tipo' : null,
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : () => _submit(ownerId),
                          child: _isSubmitting
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('Añadir Apartamento'),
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
