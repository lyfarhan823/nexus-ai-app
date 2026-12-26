import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../state/nexus_provider.dart';
import '../theme/app_theme.dart';

Future<void> showCustomConnectorSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _CustomConnectorSheet(),
  );
}

class _CustomConnectorSheet extends StatefulWidget {
  const _CustomConnectorSheet();

  @override
  State<_CustomConnectorSheet> createState() => _CustomConnectorSheetState();
}

class _CustomConnectorSheetState extends State<_CustomConnectorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _endpointCtrl = TextEditingController();
  final _apiKeyCtrl = TextEditingController();
  CustomConnectorType _type = CustomConnectorType.apiKey;
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _endpointCtrl.dispose();
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await context.read<NexusProvider>().addCustomConnector(
      name: _nameCtrl.text,
      description: _descCtrl.text,
      type: _type,
      endpointUrl: _endpointCtrl.text,
      apiKey: _apiKeyCtrl.text,
    );
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connector "${_nameCtrl.text.trim()}" saved locally'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Add Custom Connector',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Save an API key, Webhook URL, or MCP Server endpoint locally on your device.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  _typeChip('API Key', CustomConnectorType.apiKey),
                  _typeChip('Webhook', CustomConnectorType.webhook),
                  _typeChip('MCP Server', CustomConnectorType.mcpServer),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Connector Name',
                  hintText: 'e.g. Supabase Prod / Slack Webhook',
                  prefixIcon: Icon(Icons.hub_rounded),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a connector name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'Short summary of what this connector provides',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _endpointCtrl,
                decoration: InputDecoration(
                  labelText: switch (_type) {
                    CustomConnectorType.apiKey => 'Base API URL',
                    CustomConnectorType.webhook => 'Webhook URL',
                    CustomConnectorType.mcpServer => 'MCP Server Endpoint',
                  },
                  hintText: switch (_type) {
                    CustomConnectorType.apiKey => 'https://api.example.com/v1',
                    CustomConnectorType.webhook => 'https://hooks.example.com/...',
                    CustomConnectorType.mcpServer => 'https://mcp.example.com/sse',
                  },
                  prefixIcon: const Icon(Icons.link_rounded),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter an endpoint URL'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _apiKeyCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'API Key / Secret Token',
                  hintText: 'Stored locally via SharedPreferences',
                  prefixIcon: const Icon(Icons.vpn_key_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppRadii.control),
                    boxShadow: AppShadows.primaryGlow,
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.add_link_rounded, color: Colors.white),
                    label: const Text(
                      'Save & Connect',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeChip(String label, CustomConnectorType value) {
    final selected = _type == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _type = value),
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surfaceSubtle,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
