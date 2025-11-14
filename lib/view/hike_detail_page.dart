import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/hike.dart';
import '../models/observation.dart';
import '../viewmodels/hike_detail_viewmodel.dart';
import 'add_edit_observation.dart'; // Corrected import path

class HikeDetailPage extends StatelessWidget {
  final int hikeId;
  const HikeDetailPage({super.key, required this.hikeId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HikeDetailViewModel(hikeId: hikeId),
      child: Consumer<HikeDetailViewModel>(
        builder: (context, vm, child) {
          return Scaffold(
            appBar: AppBar(
              title: Text(vm.hike?.name ?? 'Hike Details'),
            ),
            body: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : vm.hike == null
                ? const Center(child: Text('Hike not found.'))
                : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHikeInfoCard(vm.hike!),
                  const Divider(height: 30),
                  _buildObservationSection(context, vm),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHikeInfoCard(Hike hike) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(hike.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 8),
            _buildDetailRow(Icons.location_on, 'Location', hike.location),
            _buildDetailRow(Icons.calendar_today, 'Date', DateFormat('dd/MM/yyyy').format(DateTime.parse(hike.date))),
            _buildDetailRow(Icons.park, 'Parking', hike.parking == 1 ? 'Yes' : 'No'),
            _buildDetailRow(Icons.straighten, 'Length', '${hike.lengthKm} km'),
            _buildDetailRow(Icons.leaderboard, 'Difficulty', hike.difficulty),

            const SizedBox(height: 10),
            Text('Description:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
            Text(hike.description ?? 'No description available.'),

            if (hike.terrain?.isNotEmpty == true)
              _buildDetailRow(Icons.terrain, 'Terrain', hike.terrain!),
            if (hike.notes?.isNotEmpty == true)
              _buildDetailRow(Icons.notes, 'Notes', hike.notes!),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.green[700]),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildObservationSection(BuildContext context, HikeDetailViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Observations', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            // (c) Add Observation Button
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.green),
              onPressed: () => _showAddObservationModal(context, vm, null),
            ),
          ],
        ),
        const SizedBox(height: 10),
        vm.observations.isEmpty
            ? const Center(child: Text('No observations added for this hike yet.'))
            : ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: vm.observations.length,
          itemBuilder: (context, index) {
            final obs = vm.observations[index];
            return _ObservationListItem(
              observation: obs,
              vm: vm,
              onEdit: (o) => _showAddObservationModal(context, vm, o),
              onDelete: (id) => _confirmDeleteObservation(context, vm, id),
            );
          },
        ),
      ],
    );
  }

  void _showAddObservationModal(BuildContext context, HikeDetailViewModel vm, Observation? obs) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddEditObservationModal(
        hikeId: vm.hikeId,
        observation: obs,
        onSave: (o, c) {
          if (obs == null) {
            vm.addObservation(o, c);
          } else {
            // Update existing observation
            vm.updateObservation(obs.copyWith(observation: o, comments: c, time: DateTime.now()));
          }
        },
      ),
    );
  }

  void _confirmDeleteObservation(BuildContext context, HikeDetailViewModel vm, int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Observation?'),
        content: const Text('Are you sure you want to delete this observation?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              vm.deleteObservation(id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Observation successfully deleted.')));
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _ObservationListItem extends StatelessWidget {
  final Observation observation;
  final HikeDetailViewModel vm;
  final Function(Observation) onEdit;
  final Function(int) onDelete;

  const _ObservationListItem({
    required this.observation,
    required this.vm,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: ListTile(
        title: Text(observation.observation, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Time: ${DateFormat('HH:mm, dd/MM/yyyy').format(observation.time)}'),
            if (observation.comments?.isNotEmpty == true)
              Text('Comment: ${observation.comments}', style: const TextStyle(fontStyle: FontStyle.italic)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
              onPressed: () => onEdit(observation),
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 20, color: Colors.red),
              onPressed: () => onDelete(observation.id!),
            ),
          ],
        ),
      ),
    );
  }
}

// Adds copyWith to Observation for easy updates.
extension ObservationExtension on Observation {
  Observation copyWith({
    int? id,
    int? hikeId,
    String? observation,
    DateTime? time,
    String? comments,
  }) {
    return Observation(
      id: id ?? this.id,
      hikeId: hikeId ?? this.hikeId,
      observation: observation ?? this.observation,
      time: time ?? this.time,
      comments: comments ?? this.comments,
    );
  }
}