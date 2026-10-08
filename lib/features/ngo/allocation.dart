import 'package:flutter/material.dart';

import '../../repositories/ngo_repository.dart';
import '../../models/relief_request.dart';
import '../../models/assignment.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';

/// Full allocation history across all requests this NGO has contributed
/// resources to.
class NgoAllocationScreen extends StatefulWidget {
  const NgoAllocationScreen({super.key});

  @override
  State<NgoAllocationScreen> createState() => _NgoAllocationScreenState();
}

class _NgoAllocationScreenState extends State<NgoAllocationScreen> {
  final _repo = NgoRepository();
  late Future<List<Assignment>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.getAllocationHistory();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repo.getAllocationHistory());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Assignment>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading allocation history...');
        }
        if (snapshot.hasError) {
          return AppErrorWidget(
            message: 'Could not load allocation history.',
            onRetry: _refresh,
          );
        }
        final allocations = snapshot.data ?? [];
        if (allocations.isEmpty) {
          return const Center(child: Text('No allocations recorded yet.'));
        }
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: allocations.length,
            itemBuilder: (context, index) {
              final a = allocations[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.handshake_outlined),
                  title: Text('Request #${a.requestId}'),
                  subtitle: Text(
                    'Status: ${a.status} • Accepted '
                    '${a.acceptedAt.toLocal()}',
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Bottom sheet used from [NgoRequestsScreen] to allocate a resource
/// batch against a single request.
class AllocationSheet extends StatefulWidget {
  final ReliefRequest request;

  const AllocationSheet({super.key, required this.request});

  @override
  State<AllocationSheet> createState() => _AllocationSheetState();
}

class _AllocationSheetState extends State<AllocationSheet> {
  final _repo = NgoRepository();
  final _quantityController = TextEditingController(text: '1');
  final _notesController = TextEditingController();

  ResourceItem? _selectedResource;
  List<ResourceItem> _resources = [];
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadResources();
  }

  Future<void> _loadResources() async {
    try {
      final resources = await _repo.getResources();
      setState(() {
        _resources = resources;
        _selectedResource = resources.isNotEmpty ? resources.first : null;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Could not load resources.';
        _loading = false;
      });
    }
  }

  Future<void> _submit() async {
    if (_selectedResource == null) return;
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    if (quantity <= 0) return;

    setState(() => _submitting = true);
    try {
      await _repo.allocateResource(
        requestId: widget.request.id,
        resourceId: _selectedResource!.id,
        quantity: quantity,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      setState(() {
        _submitting = false;
        _error = 'Allocation failed. It will retry once you are back online.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: _loading
          ? const LoadingWidget()
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Allocate resources to request #${widget.request.id}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ResourceItem>(
                  initialValue: _selectedResource,
                  decoration: const InputDecoration(labelText: 'Resource'),
                  items: [
                    for (final r in _resources)
                      DropdownMenuItem(
                        value: r,
                        child: Text('${r.name} (${r.quantity} ${r.unit})'),
                      ),
                  ],
                  onChanged: (v) => setState(() => _selectedResource = v),
                ),
                TextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),
                TextField(
                  controller: _notesController,
                  decoration:
                      const InputDecoration(labelText: 'Notes (optional)'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const CircularProgressIndicator()
                        : const Text('Confirm allocation'),
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
