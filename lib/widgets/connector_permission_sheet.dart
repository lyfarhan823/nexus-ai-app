import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/app_models.dart';
import '../state/nexus_provider.dart';
import '../theme/app_theme.dart';

/// Opens a sleek One-Click Permission & Browser Connect modal for any connector.
Future<void> showConnectorPermissionSheet(
  BuildContext context,
  ConnectorItem item,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ConnectorPermissionSheet(item: item),
  );
}

class _ConnectorPermissionSheet extends StatefulWidget {
  const _ConnectorPermissionSheet({required this.item});

  final ConnectorItem item;

  @override
  State<_ConnectorPermissionSheet> createState() =>
      _ConnectorPermissionSheetState();
}

class _ConnectorPermissionSheetState extends State<_ConnectorPermissionSheet> {
  bool _isConnecting = false;
  String _statusStep = '';

  List<String> get _resolvedPermissions {
    if (widget.item.permissions.isNotEmpty) return widget.item.permissions;
    return switch (widget.item.id) {
      'github' => [
          'View and sync repositories',
          'Push code commits & branches',
          'Trigger GitHub Actions APK builds',
        ],
      'vercel' => [
          'Create preview & production deploys',
          'Read live URLs & build status',
          'Sync project environment settings',
        ],
      'render' => [
          'List web services & workers',
          'Trigger manual & auto deploys',
          'Inspect runtime build logs',
        ],
      'heroku' => [
          'View apps & dyno status',
          'Manage releases & config vars',
          'Read application log streams',
        ],
      _ => [
          'Send authenticated workspace requests',
          'Receive tool status & responses',
        ],
    };
  }

  String get _resolvedAuthUrl {
    if (widget.item.authUrl?.isNotEmpty == true) return widget.item.authUrl!;
    return switch (widget.item.id) {
      'github' => 'https://github.com/login',
      'vercel' => 'https://vercel.com/login',
      'render' => 'https://dashboard.render.com/login',
      'heroku' => 'https://id.heroku.com/login',
      _ => widget.item.endpointUrl ?? 'https://antigravity.google',
    };
  }

  Future<void> _openServiceInBrowser() async {
    try {
      await launchUrl(
        Uri.parse(_resolvedAuthUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
  }

  Future<void> _allowAndConnect({bool openBrowserFirst = false}) async {
    setState(() {
      _isConnecting = true;
      _statusStep = openBrowserFirst
          ? 'Opening ${widget.item.name} in browser...'
          : 'Requesting permissions for ${widget.item.name}...';
    });

    if (openBrowserFirst) {
      await _openServiceInBrowser();
    }

    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _statusStep = 'Linking ${widget.item.name} to Nexus AI...');

    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    await context.read<NexusProvider>().setConnectorConnected(
      id: widget.item.id,
      connected: true,
    );

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.item.name} connected with permissions!'),
      ),
    );
  }

  Future<void> _disconnect() async {
    await context.read<NexusProvider>().setConnectorConnected(
      id: widget.item.id,
      connected: false,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${widget.item.name} disconnected')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final (IconData icon, Color bg, Color fg) = switch (item.id) {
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

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header bridge Nexus <-> Service
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Icon(icon, size: 28, color: fg),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (item.connected)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.successTint,
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                            child: const Text(
                              'Connected',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.success,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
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
            ],
          ),
          const SizedBox(height: 18),

          // Permissions Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.connected
                      ? 'Active Permissions'
                      : 'Nexus AI will be able to:',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                ..._resolvedPermissions.map(
                  (perm) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: AppColors.successTint,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            perm,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_isConnecting) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceIndigoTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _statusStep,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 18),

          if (!item.connected) ...[
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  borderRadius: BorderRadius.circular(AppRadii.control),
                  boxShadow: AppShadows.primaryGlow,
                ),
                child: ElevatedButton.icon(
                  onPressed: _isConnecting ? null : () => _allowAndConnect(),
                  icon: const Icon(Icons.bolt_rounded, color: Colors.white),
                  label: Text(
                    'Allow & Connect ${item.name}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _isConnecting
                  ? null
                  : () => _allowAndConnect(openBrowserFirst: true),
              icon: const Icon(Icons.open_in_browser_rounded, size: 17),
              label: Text('Sign in on ${item.name} Browser & Connect'),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _openServiceInBrowser,
                    icon: const Icon(Icons.open_in_new_rounded, size: 17),
                    label: Text('Open ${item.name}'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _disconnect,
                    icon: const Icon(
                      Icons.link_off_rounded,
                      size: 17,
                      color: AppColors.error,
                    ),
                    label: const Text(
                      'Disconnect',
                      style: TextStyle(color: AppColors.error),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: AppColors.error.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
