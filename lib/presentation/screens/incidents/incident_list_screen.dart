import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/controllers/controllers.dart';

class IncidentListScreen extends ConsumerStatefulWidget {
  static const String name = 'incident_list_screen';

  const IncidentListScreen({super.key});

  @override
  ConsumerState<IncidentListScreen> createState() => _IncidentListScreenState();
}

class _IncidentListScreenState extends ConsumerState<IncidentListScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar incidencias al inicializar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(incidentControllerProvider.notifier).loadIncidents();
    });
  }

  @override
  Widget build(BuildContext context) {
    final incidentState = ref.watch(incidentControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Incidencias'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.pushNamed(context, '/incidents');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtros
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: FilterChip(
                    label: const Text('Todas'),
                    selected: true,
                    onSelected: (selected) {
                      if (selected) {
                        ref.read(incidentControllerProvider.notifier).loadIncidents();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilterChip(
                    label: const Text('Abiertas'),
                    selected: false,
                    onSelected: (selected) {
                      // Implementar filtro por estado
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilterChip(
                    label: const Text('Resueltas'),
                    selected: false,
                    onSelected: (selected) {
                      // Implementar filtro por estado
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Lista de incidencias
          Expanded(
            child: incidentState.isLoadingIncidents
                ? const Center(child: CircularProgressIndicator())
                : incidentState.incidents.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.assignment_outlined,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No hay incidencias',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: incidentState.incidents.length,
                        itemBuilder: (context, index) {
                          final incident = incidentState.incidents[index];
                          return IncidentCard(
                            incident: incident,
                            onTap: () {
                              _showIncidentDetail(context, incident);
                            },
                            onStatusChange: (newStatus) {
                              ref.read(incidentControllerProvider.notifier)
                                  .updateIncidentState(incident.incidentId, newStatus);
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  void _showIncidentDetail(BuildContext context, Incident incident) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Detalle de Incidencia'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('ID:', incident.incidentId),
                _buildDetailRow('Descripción:', incident.description),
                _buildDetailRow('Estado:', _getStatusText(incident.state)),
                _buildDetailRow('Fecha de reporte:', _formatDate(incident.reportDate)),
                if (incident.resolveDate != null)
                  _buildDetailRow('Fecha de resolución:', _formatDate(incident.resolveDate!)),
                _buildDetailRow('Apartamento ID:', incident.apartmentId),
                _buildDetailRow('Empresa ID:', incident.companyId),
                _buildDetailRow('Operador ID:', incident.operatorId),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  String _getStatusText(IncidentState state) {
    switch (state) {
      case IncidentState.todo:
        return 'Por hacer';
      case IncidentState.inProgress:
        return 'En progreso';
      case IncidentState.done:
        return 'Hecho';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class IncidentCard extends StatelessWidget {
  final Incident incident;
  final VoidCallback onTap;
  final Function(IncidentState) onStatusChange;

  const IncidentCard({
    super.key,
    required this.incident,
    required this.onTap,
    required this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(incident.state);
    final statusText = _getStatusText(incident.state);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: statusColor,
          child: Icon(
            _getStatusIcon(incident.state),
            color: Colors.white,
          ),
        ),
        title: Text(
          incident.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Estado: $statusText',
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              'Fecha: ${_formatDate(incident.reportDate)}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: PopupMenuButton<IncidentState>(
          onSelected: onStatusChange,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: IncidentState.todo,
              child: Text('Marcar como por hacer'),
            ),
            const PopupMenuItem(
              value: IncidentState.inProgress,
              child: Text('Marcar en progreso'),
            ),
            const PopupMenuItem(
              value: IncidentState.done,
              child: Text('Marcar como hecho'),
            ),
          ],
        ),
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
        return 'Hecho';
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
    return '${date.day}/${date.month}/${date.year}';
  }
}
