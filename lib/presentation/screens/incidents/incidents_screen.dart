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
  String? selectedApartment;
  String? selectedCompany;
  String? selectedOperator;

  // Opciones temporales (en el futuro se cargarán desde la base de datos)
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

  void _resetForm() {
    _descriptionController.clear();
    setState(() {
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
                  if (uploadedPhotos.isNotEmpty) ...[
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: uploadedPhotos.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(uploadedPhotos[index]),
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        uploadedPhotos.removeAt(index);
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  
                  // Botón para agregar fotos
                  OutlinedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Agregar fotos'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Apartamento
                  Text(
                    'Apartamento',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  apartmentsAsync.when(
                    data: (apartments) {
                      if (apartments.isEmpty) {
                        return Container(
                          height: 60,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Text('No hay apartamentos disponibles'),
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