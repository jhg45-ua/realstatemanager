import 'package:flutter/material.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class IncidentsScreen extends StatefulWidget {
  static const String name = 'incidents_screen';

  const IncidentsScreen({super.key});

  @override
  State<IncidentsScreen> createState() => _IncidentsScreenState();
}

class _IncidentsScreenState extends State<IncidentsScreen> {
  
  // Lista de fotos adjuntas
  List<String> uploadedPhotos = [];

  // Prioridad seleccionada
  String selectedPriority = 'Baja';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportar Incidente')),
      body: UnfocusOnTap(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                'Descripción del incidente',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              TextFormField(
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Describe el incidente aquí...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              
              const SizedBox(height: 20),
              Text(
                'Fotos adjuntas',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              // Fotos adjuntas con icono de eliminar solo si hay fotos
              const SizedBox(height: 8),
              if (uploadedPhotos.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: uploadedPhotos.asMap()
                  .map((index, photos) => MapEntry(
                    index, 
                    Stack(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(image: FileImage(File(photos)), fit: BoxFit.cover)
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
                            icon: Icon(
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
              Text(
                'Prioridad',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedPriority,
                decoration: InputDecoration(
                  labelText: 'Selecciona la prioridad',
                  labelStyle: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Theme.of(context).primaryColor),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Theme.of(context).textTheme.bodyLarge?.color),
                iconSize: 24,
                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 16),
                items: [
                  DropdownMenuItem(
                    value: 'Baja',
                    child: Text('Baja', style: TextStyle(color: Colors.green)),
                  ),
                  DropdownMenuItem(
                    value: 'Media',
                    child: Text('Media', style: TextStyle(color: Colors.orange)),
                  ),
                  DropdownMenuItem(
                    value: 'Alta',
                    child: Text('Alta', style: TextStyle(color: Colors.red)),
                  ),
                ],
                onChanged: (String? value) {
                  setState(() {
                    selectedPriority = value!;
                  });
                  FocusScope.of(context).unfocus();
                },
              ),
              
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Enviar Incidencia'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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