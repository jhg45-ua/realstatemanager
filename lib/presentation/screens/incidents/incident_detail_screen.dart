import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/widgets/incident_photo_gallery.dart';

class IncidentDetailScreen extends ConsumerWidget {
  static const String name = 'incident_detail_screen';
  
  final Incident incident;
  final String apartmentName;

  const IncidentDetailScreen({
    super.key,
    required this.incident,
    required this.apartmentName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Incidencia'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildInfoCard(),
            const SizedBox(height: 24),
            // Add photo gallery if there are photos
            if (incident.imageID.isNotEmpty) ...[
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: IncidentPhotoGallery(
                    imageIds: incident.imageID,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      elevation: 3,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: _getStatusColor(incident.state),
                  child: Icon(
                    _getStatusIcon(incident.state),
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        apartmentName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(incident.state),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getStatusText(incident.state),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información de la Incidencia',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Descripción:', incident.description),
            _buildDetailRow('Estado:', _getStatusText(incident.state)),
            _buildDetailRow('Fecha de reporte:', _formatDate(incident.reportDate)),
            if (incident.resolveDate != null)
              _buildDetailRow('Fecha de resolución:', _formatDate(incident.resolveDate!)),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(IncidentState state) {
    switch (state) {
      case IncidentState.todo:
        return Colors.orange;
      case IncidentState.inProgress:
        return Colors.blue;
      case IncidentState.done:
        return Colors.green;
    }
  }

  String _getStatusText(IncidentState state) {
    switch (state) {
      case IncidentState.todo:
        return 'Por hacer';
      case IncidentState.inProgress:
        return 'En progreso';
      case IncidentState.done:
        return 'Resuelto';
    }
  }

  IconData _getStatusIcon(IncidentState state) {
    switch (state) {
      case IncidentState.todo:
        return Icons.assignment_outlined;
      case IncidentState.inProgress:
        return Icons.construction;
      case IncidentState.done:
        return Icons.check_circle_outline;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
