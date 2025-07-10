import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:realstatemanager/presentation/controllers/controllers.dart';
import 'package:realstatemanager/presentation/providers/apartments_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class IncidentsScreen extends ConsumerStatefulWidget {
  static const String name = 'incidents_screen';

  const IncidentsScreen({super.key});

  @override
  ConsumerState<IncidentsScreen> createState() => _IncidentsScreenState();
}

class _IncidentsScreenState extends ConsumerState<IncidentsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  
  // Lista de fotos adjuntas
  List<String> uploadedPhotos = [];
  
  // Valores seleccionados
  String selectedPriority = 'Baja';
  String? selectedApartment;
  String? selectedCompany;
  String? selectedOperator;

  // Opciones temporales (en el futuro se cargarán desde la base de datos)
  final List<String> priorities = ['Baja', 'Media', 'Alta'];
  final List<Map<String, String>> companies = [
    {'id': '1', 'name': 'Empresa Mantenimiento A'},
    {'id': '2', 'name': 'Empresa Mantenimiento B'},
  ];
  final List<Map<String, String>> operators = [
    {'id': '1', 'name': 'Operador Juan'},
    {'id': '2', 'name': 'Operador María'},
    {'id': '3', 'name': 'Operador Carlos'},
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(incidentControllerProvider.notifier);
    
    final success = await controller.reportIncident(
      description: _descriptionController.text.trim(),
      apartmentId: selectedApartment!,
      companyId: selectedCompany!,
      operatorId: selectedOperator!,
      priority: selectedPriority,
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

  void _resetForm() {
    _descriptionController.clear();
    setState(() {
      selectedPriority = 'Baja';
      selectedApartment = null;
      selectedCompany = null;
      selectedOperator = null;
      uploadedPhotos.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final incidentState = ref.watch(incidentControllerProvider);
    final apartmentsAsync = ref.watch(getAllApartmentsProvider);
    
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
                  // Descripción del incidente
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
                  
                  // Fotos adjuntas
                  Text(
                    'Fotos adjuntas',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  
                  // Mostrar fotos adjuntas si existen
                  if (uploadedPhotos.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: uploadedPhotos.asMap()
                      .map((index, photo) => MapEntry(
                        index, 
                        Stack(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: FileImage(File(photo)), 
                                  fit: BoxFit.cover
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              child: IconButton(
                                onPressed: () {
                                  setState(() {
                                    uploadedPhotos.removeAt(index);
                                  });
                                }, 
                                icon: const Icon(
                                  Icons.delete_outlined, 
                                  color: Colors.white,
                                )
                              ),
                            )
                          ],
                        )
                      )).values.toList(),
                    ),
                  
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _pickImages,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.photo),
                    label: const Text('Añadir fotos'),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Apartamento
                  Text(
                    'Apartamento',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  apartmentsAsync.when(
                    data: (apartments) => DropdownButtonFormField<String>(
                      value: selectedApartment,
                      decoration: InputDecoration(
                        labelText: 'Selecciona el apartamento',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                      items: apartments.map((apartment) {
                        return DropdownMenuItem<String>(
                          value: apartment.apartmentId,
                          child: Text(apartment.nickname),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedApartment = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Selecciona un apartamento';
                        }
                        return null;
                      },
                    ),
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
                      labelText: 'Selecciona la empresa',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    items: companies.map((company) {
                      return DropdownMenuItem<String>(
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
                      if (value == null) {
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
                      labelText: 'Selecciona el operador',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    items: operators.map((operator) {
                      return DropdownMenuItem<String>(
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
                      if (value == null) {
                        return 'Selecciona un operador';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Prioridad
                  Text(
                    'Prioridad',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedPriority,
                    decoration: InputDecoration(
                      labelText: 'Selecciona la prioridad',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    items: priorities.map((priority) {
                      return DropdownMenuItem<String>(
                        value: priority,
                        child: Text(priority),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedPriority = value!;
                      });
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Mostrar error si existe
                  if (incidentState.errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red[300]!),
                      ),
                      child: Text(
                        incidentState.errorMessage!,
                        style: TextStyle(color: Colors.red[700]),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Botón de envío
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

  // Método para seleccionar imágenes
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