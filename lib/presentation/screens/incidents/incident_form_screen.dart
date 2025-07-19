import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:realstatemanager/presentation/controllers/controllers.dart';
import 'package:realstatemanager/presentation/providers/apartments_provider.dart';
import 'package:image_picker/image_picker.dart';

// Incident form screen that allows users to report an incident
// Provides a form-based interface for reporting an incident
class IncidentFormScreen extends ConsumerStatefulWidget {
  static const String name = 'incident_form_screen';

  const IncidentFormScreen({super.key});

  @override
  ConsumerState<IncidentFormScreen> createState() => _IncidentFormScreenState();
}

class _IncidentFormScreenState extends ConsumerState<IncidentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  
  // List of attached photos
  List<String> uploadedPhotos = [];
  
  // Selected values
  String? selectedApartment;
  String? selectedCompany;
  String? selectedOperator;

  // Temporary options (in the future they will be loaded from the database)
  final List<Map<String, String>> companies = [
    {'id': '1', 'name': 'Empresa Mantenimiento A'},
    {'id': '2', 'name': 'Empresa Mantenimiento B'},
  ];
  final List<Map<String, String>> operators = [
    {'id': '1', 'name': 'Operador Juan'},
    {'id': '2', 'name': 'Operador María'},
    {'id': '3', 'name': 'Operador Carlos'},
  ];

  // Dispose the controllers
  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  // Submit the report
  void _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(incidentControllerProvider.notifier);
    
    final success = await controller.reportIncident(
      description: _descriptionController.text.trim(),
      apartmentId: selectedApartment!,
      companyId: selectedCompany!,
      operatorId: selectedOperator!,
      photoPaths: uploadedPhotos,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incidencia reportada exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
      _resetForm();
    }
  }

  // Reset the form
  void _resetForm() {
    _descriptionController.clear();
    setState(() {
      selectedApartment = null;
      selectedCompany = null;
      selectedOperator = null;
      uploadedPhotos.clear();
    });
  }

  // Build the screen
  @override
  Widget build(BuildContext context) {
    final incidentState = ref.watch(incidentControllerProvider);
    final apartmentsAsync = ref.watch(getCurrentUserApartmentsProvider);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Reportar Incidente')),
      body: UnfocusOnTap(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Incident description
                  Text(
                    'Descripción del incidente',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Describe el incidente aquí...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'La descripción es requerida';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Photo selector
                  Text(
                    'Fotos adjuntas',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  
                  // Button to add photos
                  OutlinedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.camera_alt),
                    label: Text(uploadedPhotos.isEmpty 
                        ? 'Agregar fotos' 
                        : 'Fotos seleccionadas: ${uploadedPhotos.length}'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  
                  // Selected photos list
                  if (uploadedPhotos.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fotos seleccionadas:',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...uploadedPhotos.asMap().entries.map((entry) {
                            final index = entry.key;
                            final photoPath = entry.value;
                            final fileName = photoPath.split('/').last;
                            
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.photo,
                                    size: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      fileName,
                                      style: const TextStyle(fontSize: 14),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        uploadedPhotos.removeAt(index);
                                      });
                                    },
                                    icon: const Icon(Icons.close, size: 18),
                                    color: Colors.red,
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (uploadedPhotos.length > 1) ...[
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  uploadedPhotos.clear();
                                });
                              },
                              icon: const Icon(Icons.delete_outline, size: 16),
                              label: const Text('Eliminar todas'),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 20),
                  
                  // Apartment
                  Text(
                    'Apartamento',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  apartmentsAsync.when(
                    data: (apartments) {
                      if (apartments.isEmpty) {
                        return Container(
                          constraints: const BoxConstraints(minHeight: 140),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.orange),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.orange.shade50,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.warning, color: Colors.orange, size: 24),
                                const SizedBox(height: 8),
                                const Text(
                                  'No tienes apartamentos registrados',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Debes añadir un apartamento primero',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () => context.push('/add-apartment'),
                                    icon: const Icon(Icons.add, size: 16),
                                    label: const Text('Añadir Apartamento'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      
                      return DropdownButtonFormField<String>(
                        value: selectedApartment,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        hint: const Text('Selecciona un apartamento'),
                        items: apartments.map((apartment) {
                          return DropdownMenuItem(
                            value: apartment.apartmentId,
                            child: Text('${apartment.nickname} - ${apartment.address}'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedApartment = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Selecciona un apartamento';
                          }
                          return null;
                        },
                      );
                    },
                    loading: () => Container(
                      height: 60,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 12),
                            Text('Cargando apartamentos...'),
                          ],
                        ),
                      ),
                    ),
                    error: (error, stack) => Container(
                      height: 60,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'Error cargando apartamentos: $error',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Empresa
                  Text(
                    'Empresa de Mantenimiento',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedCompany,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    hint: const Text('Selecciona una empresa'),
                    items: companies.map((company) {
                      return DropdownMenuItem(
                        value: company['id'],
                        child: Text(company['name']!),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCompany = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Selecciona una empresa';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Operador
                  Text(
                    'Operador',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedOperator,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    hint: const Text('Selecciona un operador'),
                    items: operators.map((operator) {
                      return DropdownMenuItem(
                        value: operator['id'],
                        child: Text(operator['name']!),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedOperator = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Selecciona un operador';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Send button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: incidentState.reportState == IncidentReportState.loading
                          ? null
                          : _submitReport,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: incidentState.reportState == IncidentReportState.loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Reportar Incidente',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Method to select images
  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        uploadedPhotos.addAll(images.map((image) => image.path).toList());
      });
    }
  }
}
