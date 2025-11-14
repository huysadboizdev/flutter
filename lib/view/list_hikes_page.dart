import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/hike.dart';
import '../viewmodels/hike_list_viewmodel.dart';
import 'add_edit_hike_page.dart';
import 'hike_detail_page.dart';

class ListHikesPage extends StatelessWidget {
  const ListHikesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HikeListViewModel(),
      child: Consumer<HikeListViewModel>(
        builder: (context, vm, child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Hike List'),
              actions: [
                // (b) Reset Database Button
                IconButton(
                  icon: const Icon(Icons.delete_forever),
                  tooltip: 'Reset Database',
                  onPressed: () => _confirmReset(context, vm),
                ),
                // (d) Advanced Search Button
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  tooltip: 'Advanced Search',
                  onPressed: () => _showAdvancedSearch(context, vm),
                ),
              ],
              bottom: AppBar(
                automaticallyImplyLeading: false,
                title: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search by name or location...',
                    border: InputBorder.none,
                    icon: Icon(Icons.search, color: Colors.white),
                    hintStyle: TextStyle(color: Colors.white70),
                  ),
                  style: const TextStyle(color: Colors.white),
                  onChanged: (query) {
                    vm.searchHikes(query); // (d) Real-time basic search
                  },
                ),
              ),
            ),
            body: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : vm.hikes.isEmpty
                ? Center(
              child: Text(
                vm.isAdvancedSearch || vm.searchTerm.isNotEmpty
                    ? 'No hikes found matching the criteria.'
                    : 'No hikes have been added yet.',
                style: const TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
                : ListView.builder(
              itemCount: vm.hikes.length,
              itemBuilder: (context, index) {
                final hike = vm.hikes[index];
                return _HikeListItem(
                  hike: hike,
                  onDelete: (id) => _confirmDelete(context, vm, id),
                  onEdit: (h) => _navigateToAddEdit(context, h, vm),
                  onTap: (h) => _navigateToDetail(context, h.id!, vm),
                );
              },
            ),
            // Floating Action Button to add new Hike
            floatingActionButton: FloatingActionButton(
              onPressed: () => _navigateToAddEdit(context, null, vm),
              child: const Icon(Icons.add),
            ),
          );
        },
      ),
    );
  }

  void _confirmReset(BuildContext context, HikeListViewModel vm) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset Database?'),
        content: const Text('This action will delete ALL hike data and cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              vm.resetDatabase();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All data has been deleted.')));
            },
            child: const Text('Delete All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, HikeListViewModel vm, int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Hike?'),
        content: const Text('Are you sure you want to delete this hike?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              vm.deleteHike(id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hike successfully deleted.')));
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _navigateToAddEdit(BuildContext context, Hike? hike, HikeListViewModel vm) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditHikePage(hike: hike),
      ),
    ).then((_) => vm.performSearch()); // Reload list after returning
  }

  void _navigateToDetail(BuildContext context, int hikeId, HikeListViewModel vm) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HikeDetailPage(hikeId: hikeId),
      ),
    ).then((_) => vm.performSearch()); // Reload list after returning
  }

  void _showAdvancedSearch(BuildContext context, HikeListViewModel vm) {
    // Show advanced search form as a modal or dialog
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AdvancedSearchModal(vm: vm),
    ).then((_) {
      // If search criteria were applied, the ViewModel will automatically update
    });
  }
}

// Widget child displaying Hike details in the list
class _HikeListItem extends StatelessWidget {
  final Hike hike;
  final Function(int) onDelete;
  final Function(Hike) onEdit;
  final Function(Hike) onTap;

  const _HikeListItem({
    required this.hike,
    required this.onDelete,
    required this.onEdit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      elevation: 2,
      child: ListTile(
        onTap: () => onTap(hike),
        leading: const Icon(Icons.hiking, color: Colors.green),
        title: Text(hike.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${hike.location} | ${hike.lengthKm} km | Difficulty: ${hike.difficulty}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // (b) Edit Button
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => onEdit(hike),
            ),
            // (b) Delete Button
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => onDelete(hike.id!),
            ),
          ],
        ),
      ),
    );
  }
}

// (d) Advanced Search Modal
class _AdvancedSearchModal extends StatefulWidget {
  final HikeListViewModel vm;
  const _AdvancedSearchModal({required this.vm});

  @override
  State<_AdvancedSearchModal> createState() => __AdvancedSearchModalState();
}

class __AdvancedSearchModalState extends State<_AdvancedSearchModal> {
  late String? name;
  late String? location;
  late TextEditingController minLenController;
  late TextEditingController maxLenController;
  DateTime? fromDate;
  DateTime? toDate;

  @override
  void initState() {
    super.initState();
    // Initialize state with current search values (if any)
    name = widget.vm.searchName;
    location = widget.vm.searchLocation;
    minLenController = TextEditingController(text: widget.vm.searchMinLen?.toString());
    maxLenController = TextEditingController(text: widget.vm.searchMaxLen?.toString());
    fromDate = widget.vm.searchFromDate;
    toDate = widget.vm.searchToDate;
  }

  void _selectDate(BuildContext context, bool isFromDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isFromDate ? (fromDate ?? DateTime.now()) : (toDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isFromDate) {
          fromDate = picked;
        } else {
          toDate = picked;
        }
      });
    }
  }

  void _applySearch() {
    // 1. Update ViewModel
    widget.vm.searchName = name?.trim();
    widget.vm.searchLocation = location?.trim();
    widget.vm.searchMinLen = double.tryParse(minLenController.text);
    widget.vm.searchMaxLen = double.tryParse(maxLenController.text);
    widget.vm.searchFromDate = fromDate;
    widget.vm.searchToDate = toDate;

    // 2. Perform search
    widget.vm.performAdvancedSearch();

    // 3. Close modal
    Navigator.pop(context);
  }

  void _clearSearch() {
    widget.vm.clearAdvancedSearchCriteria();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: 24,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('Advanced Search', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Divider(),

            // Name
            TextField(
              decoration: const InputDecoration(labelText: 'Hike Name'),
              onChanged: (val) => name = val,
              controller: TextEditingController(text: name),
            ),

            // Location
            TextField(
              decoration: const InputDecoration(labelText: 'Location'),
              onChanged: (val) => location = val,
              controller: TextEditingController(text: location),
            ),

            const SizedBox(height: 10),
            const Text('Length (km)', style: TextStyle(fontWeight: FontWeight.bold)),
            // Length Range
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: minLenController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Minimum'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: maxLenController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Maximum'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Text('Date Range', style: TextStyle(fontWeight: FontWeight.bold)),

            // Date Range
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => _selectDate(context, true),
                    child: Text(fromDate == null ? 'From Date' : 'From: ${fromDate!.toIso8601String().split('T').first}'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => _selectDate(context, false),
                    child: Text(toDate == null ? 'To Date' : 'To: ${toDate!.toIso8601String().split('T').first}'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _clearSearch,
                  child: const Text('Clear Criteria', style: TextStyle(color: Colors.red)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _applySearch,
                  child: const Text('Apply Search'),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}