import 'package:flutter/material.dart';

import '../../repositories/ngo_repository.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';

/// Resource inventory screen for an NGO: food, water, medicine, shelter
/// kits and transport capacity that can be allocated against requests.
class NgoResourcesScreen extends StatefulWidget {
  const NgoResourcesScreen({super.key});

  @override
  State<NgoResourcesScreen> createState() => _NgoResourcesScreenState();
}

class _NgoResourcesScreenState extends State<NgoResourcesScreen> {
  final _repo = NgoRepository();
  late Future<List<ResourceItem>> _future;

  static const _categoryIcons = {
    'food': Icons.restaurant_outlined,
    'water': Icons.water_drop_outlined,
    'medicine': Icons.medical_services_outlined,
    'shelter': Icons.home_outlined,
    'transport': Icons.local_shipping_outlined,
  };

  @override
  void initState() {
    super.initState();
    _future = _repo.getResources();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repo.getResources());
    await _future;
  }

  Future<void> _adjustQuantity(ResourceItem item, int delta) async {
    final newQty = (item.quantity + delta).clamp(0, 1 << 30);
    await _repo.updateResourceQuantity(
      resourceId: item.id,
      newQuantity: newQty,
    );
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ResourceItem>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading resources...');
        }
        if (snapshot.hasError) {
          return AppErrorWidget(
            message: 'Could not load resource inventory.',
            onRetry: _refresh,
          );
        }
        final resources = snapshot.data ?? [];
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: resources.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = resources[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    _categoryIcons[item.category] ?? Icons.inventory_2,
                  ),
                  title: Text(item.name),
                  subtitle: Text('${item.quantity} ${item.unit} available'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => _adjustQuantity(item, -1),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => _adjustQuantity(item, 1),
                      ),
                    ],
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
