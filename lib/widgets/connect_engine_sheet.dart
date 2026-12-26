import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../state/nexus_provider.dart';
import '../theme/app_theme.dart';

Future<void> showConnectEngineSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _ConnectEngineSheet(),
  );
}

class _ConnectEngineSheet extends StatefulWidget {
  const _ConnectEngineSheet();

  @override
  State<_ConnectEngineSheet> createState() => _ConnectEngineSheetState();
}

class _ConnectEngineSheetState extends State<_ConnectEngineSheet> {
  late final TextEditingController _urlCtrl;
  late final TextEditingController _keyCtrl;
  late final TextEditingController _sessionCtrl;
  late bool _demoMode;
  late String _model;
  bool _obscureKey = true;
  bool _isSaving = false;
  String? _statusMsg;
  bool _statusOk = true;

  @override
  void initState() {
    super.initState();
    final cfg = context.read<NexusProvider>().antigravityConfig;
    _urlCtrl = TextEditingController(text: cfg.endpointUrl);
    _keyCtrl = TextEditingController(text: cfg.apiKey);
    _sessionCtrl = TextEditingController(text: cfg.sessionId);
    _demoMode = cfg.demoMode;
    _model = cfg.activeModel;
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _keyCtrl.dispose();
    _sessionCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _isSaving = true;
      _statusMsg = null;
    });
    final provider = context.read<NexusProvider>();
    final nextConfig = AntigravityConfig(
      isConnected: true,
      endpointUrl: _urlCtrl.text.trim(),
      apiKey: _keyCtrl.text.trim(),
      sessionId: _sessionCtrl.text.trim().isEmpty
          ? 'ag-session-v2'
          : _sessionCtrl.text.trim(),
      activeModel: _model,
      demoMode: _demoMode,
    );
    final res = await provider.saveAntigravityConfig(nextConfig);
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _statusOk = res.ok;
      _statusMsg = res.message;
    });
    if (res.ok) {
      await Future<void>.delayed(const Duration(milliseconds: 550));
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final models = context.read<NexusProvider>().availableModels;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.electrical_services_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Connect Antigravity Engine',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Link your agent session or API inside Nexus AI',
                        style: TextStyle(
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceIndigoTint,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.18),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sandbox / Demo Session',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Use built-in simulated engine without API key',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _demoMode,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    onChanged: (v) => setState(() => _demoMode = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Default Agent Model',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: models.contains(_model) ? _model : models.first,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
              ),
              items: models
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _model = v);
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'Endpoint URL',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _urlCtrl,
              enabled: !_demoMode,
              decoration: const InputDecoration(
                hintText: 'https://your-antigravity-host/v2/agent',
                prefixIcon: Icon(Icons.link_rounded),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'API Key / Session Token',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _keyCtrl,
              enabled: !_demoMode,
              obscureText: _obscureKey,
              decoration: InputDecoration(
                hintText: 'ag_live_••••••••••••',
                prefixIcon: const Icon(Icons.key_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureKey ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                  ),
                  onPressed: () => setState(() => _obscureKey = !_obscureKey),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Session ID',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _sessionCtrl,
              decoration: const InputDecoration(
                hintText: 'ag-session-v2',
                prefixIcon: Icon(Icons.fingerprint_rounded),
              ),
            ),
            if (_statusMsg != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _statusOk ? AppColors.successTint : AppColors.errorTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      _statusOk ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                      size: 18,
                      color: _statusOk ? AppColors.success : AppColors.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _statusMsg!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: _statusOk ? AppColors.success : AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(AppRadii.control),
                  boxShadow: AppShadows.primaryGlow,
                ),
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _demoMode
                              ? 'Activate Sandbox Engine'
                              : 'Save & Connect Engine',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
