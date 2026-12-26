import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../state/nexus_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_connector_sheet.dart';

/// Screen 05: Plugins & Connectors Hub matching the Nexus AI design sheet.
class ConnectorsScreen extends StatefulWidget {
  const ConnectorsScreen({
    super.key,
    required this.onOpenDrawer,
  });

  final VoidCallback onOpenDrawer;

  @override
  State<ConnectorsScreen> createState() => _ConnectorsScreenState();
}

class _ConnectorsScreenState extends State<ConnectorsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';

  static const List<String> _categories = [
    'All',
    'Code',
    'Deploy',
    'Database',
    'Custom',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NexusProvider>();
    final query = _searchCtrl.text.trim().toLowerCase();

    final filtered = provider.connectors.where((c) {
      final matchesCat =
          _selectedCategory == 'All' || c.categoryLabel == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          c.name.toLowerCase().contains(query) ||
          c.description.toLowerCase().contains(query);
      return matchesCat && matchesQuery;
    }).toList();

    final primaryList = filtered.where((c) => !c.isCustom && (c.id == 'github' || c.id == 'vercel')).toList();
    final compactList = filtered.where((c) => !c.isCustom && (c.id == 'render' || c.id == 'heroku')).toList();
    final customList = filtered.where((c) => c.isCustom).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text('Connect Your Dev Stack'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          // Search Marketplace
          TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search Marketplace',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 14),

          // Category Filter Chips
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final active = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: active,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: active ? AppColors.primary : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AppColors.textPrimary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // Full-width primary cards (GitHub, Vercel)
          ...primaryList.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _FullConnectorCard(
                item: item,
                onToggle: () => provider.toggleConnector(item.id),
              ),
            ),
          ),

          // 2-column compact row (Render, Heroku) matching design sheet
          if (compactList.isNotEmpty) ...[
            Row(
              children: compactList
                  .map(
                    (item) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: item == compactList.first && compactList.length > 1
                              ? 10
                              : 0,
                        ),
                        child: _CompactConnectorCard(
                          item: item,
                          onToggle: () => provider.toggleConnector(item.id),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
          ],

          // User-added custom connectors
          ...customList.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _FullConnectorCard(
                item: item,
                onToggle: () => provider.toggleConnector(item.id),
                onDelete: () => provider.deleteCustomConnector(item.id),
              ),
            ),
          ),

          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'No connectors match your filter.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),

          const SizedBox(height: 4),

          // Prominent "+ Add Custom Connector" Card
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
                width: 1.4,
              ),
              boxShadow: AppShadows.card,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.card),
                onTap: () => showCustomConnectorSheet(context),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: 30,
                        color: AppColors.primary,
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Add Custom Connector',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        '(API / Webhook / MCP Server)',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FullConnectorCard extends StatelessWidget {
  const _FullConnectorCard({
    required this.item,
    required this.onToggle,
    this.onDelete,
  });

  final ConnectorItem item;
  final VoidCallback onToggle;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Row(
            children: [
              _ConnectorIcon(id: item.id, isCustom: item.isCustom),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      item.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (item.connected)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successTint,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: const Text(
                    'Connected',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ),
              if (onDelete != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: AppColors.textMuted,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: item.connected ? null : onToggle,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    item.connected ? 'Connected' : 'Connect',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: item.connected
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: item.connected
                        ? AppColors.primaryGradient
                        : const LinearGradient(
                            colors: [Color(0xFFE2E8F0), Color(0xFFE2E8F0)],
                          ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ElevatedButton(
                    onPressed: onToggle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      item.connected ? 'Disconnect' : 'Connect',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: item.connected
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompactConnectorCard extends StatelessWidget {
  const _CompactConnectorCard({
    required this.item,
    required this.onToggle,
  });

  final ConnectorItem item;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ConnectorIcon(id: item.id, size: 32),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: item.connected
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.successTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextButton(
                      onPressed: onToggle,
                      child: const Text(
                        'Connected',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  )
                : OutlinedButton(
                    onPressed: onToggle,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Connect',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ConnectorIcon extends StatelessWidget {
  const _ConnectorIcon({
    required this.id,
    this.isCustom = false,
    this.size = 40,
  });

  final String id;
  final bool isCustom;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color bg, Color fg) = switch (id) {
      'github' => (
          Icons.code_rounded,
          const Color(0xFFF1F5F9),
          const Color(0xFF0F172A),
        ),
      'vercel' => (
          Icons.change_history_rounded,
          const Color(0xFFF1F5F9),
          const Color(0xFF0F172A),
        ),
      'render' => (
          Icons.cloud_queue_rounded,
          const Color(0xFFECFDF5),
          const Color(0xFF059669),
        ),
      'heroku' => (
          Icons.dns_rounded,
          const Color(0xFFF5F3FF),
          const Color(0xFF7C3AED),
        ),
      _ => (
          Icons.extension_rounded,
          AppColors.surfaceIndigoTint,
          AppColors.primary,
        ),
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size * 0.54, color: fg),
    );
  }
}
