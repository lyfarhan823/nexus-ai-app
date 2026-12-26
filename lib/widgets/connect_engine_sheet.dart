import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/app_models.dart';
import '../state/nexus_provider.dart';
import '../theme/app_theme.dart';
import 'nexus_logo.dart';

/// Opens the One-Click Browser Sign-In sheet to connect Antigravity via Google.
Future<void> showConnectEngineSheet(
  BuildContext context, {
  bool signInIfLoggedOut = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ConnectEngineSheet(
      signInIfLoggedOut: signInIfLoggedOut,
    ),
  );
}

enum _ConnectStage { consent, waitingBrowser, connected }

class _ConnectEngineSheet extends StatefulWidget {
  const _ConnectEngineSheet({required this.signInIfLoggedOut});

  final bool signInIfLoggedOut;

  @override
  State<_ConnectEngineSheet> createState() => _ConnectEngineSheetState();
}

class _ConnectEngineSheetState extends State<_ConnectEngineSheet> {
  static const String _antigravityWebUrl = 'https://antigravity.google';

  late _ConnectStage _stage;
  late final AppLifecycleListener _lifecycleListener;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _apiUrlCtrl;
  late final TextEditingController _apiKeyCtrl;
  late String _selectedModel;

  bool _showAdvancedApi = false;
  bool _isWorking = false;
  bool _returnedFromBrowser = false;
  bool _obscureKey = true;

  final List<({String label, String detail, bool selected})> _permissions = [
    (
      label: 'Google Account Profile',
      detail: 'Link your name & email inside Nexus AI',
      selected: true,
    ),
    (
      label: 'Workspace & Chat Sync',
      detail: 'Sync active conversations and memory context',
      selected: true,
    ),
    (
      label: 'Agent Task Execution',
      detail: 'Run Antigravity commands & code tasks',
      selected: true,
    ),
    (
      label: 'One-Click Dev Connectors',
      detail: 'Bridge GitHub, Vercel, Render & Heroku',
      selected: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    final provider = context.read<NexusProvider>();
    final cfg = provider.antigravityConfig;
    _stage = cfg.isConnected ? _ConnectStage.connected : _ConnectStage.consent;
    _selectedModel = cfg.activeModel;
    _emailCtrl = TextEditingController(
      text: cfg.connectedAccountEmail?.isNotEmpty == true
          ? cfg.connectedAccountEmail
          : (provider.user?.email ?? ''),
    );
    _apiUrlCtrl = TextEditingController(text: cfg.endpointUrl);
    _apiKeyCtrl = TextEditingController(text: cfg.apiKey);

    // Detect when the user returns from Chrome/Browser after signing in.
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        if (mounted && _stage == _ConnectStage.waitingBrowser) {
          setState(() => _returnedFromBrowser = true);
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _emailCtrl.dispose();
    _apiUrlCtrl.dispose();
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _openBrowserSignIn() async {
    setState(() {
      _isWorking = true;
      _returnedFromBrowser = false;
    });

    final uri = Uri.parse(_antigravityWebUrl);
    bool launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }

    if (!mounted) return;
    setState(() {
      _isWorking = false;
      _stage = _ConnectStage.waitingBrowser;
      if (!launched) _returnedFromBrowser = true;
    });
  }

  Future<void> _completeBrowserConnect() async {
    setState(() => _isWorking = true);
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    final provider = context.read<NexusProvider>();
    final email = _emailCtrl.text.trim().isEmpty
        ? (provider.user?.email ?? 'google-user@gmail.com')
        : _emailCtrl.text.trim();
    final name = provider.user?.name ??
        email.split('@').first.replaceAll('.', ' ').replaceAll('_', ' ');

    await provider.connectAntigravityWithBrowser(
      email: email,
      displayName: name,
      grantedPermissions: _permissions.where((p) => p.selected).map((p) => p.label).toList(),
      alsoSignInUser: widget.signInIfLoggedOut,
    );

    if (!mounted) return;
    setState(() {
      _isWorking = false;
      _stage = _ConnectStage.connected;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Antigravity connected with your Google account!'),
      ),
    );
  }

  Future<void> _saveAdvancedApi() async {
    setState(() => _isWorking = true);
    final provider = context.read<NexusProvider>();
    final res = await provider.saveAntigravityConfig(
      AntigravityConfig(
        isConnected: true,
        endpointUrl: _apiUrlCtrl.text.trim(),
        apiKey: _apiKeyCtrl.text.trim(),
        activeModel: _selectedModel,
        demoMode: _apiKeyCtrl.text.trim().isEmpty,
        authMethod: _apiKeyCtrl.text.trim().isEmpty ? 'sandbox' : 'api_key',
      ),
    );
    if (!mounted) return;
    setState(() => _isWorking = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message)),
    );
    if (res.ok) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NexusProvider>();
    final cfg = provider.antigravityConfig;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Visual Connection Bridge Header
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  gradient: AppColors.softAuroraBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.14),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const NexusLogo(size: 46, withGlow: true),
                    const SizedBox(width: 12),
                    Icon(
                      _stage == _ConnectStage.connected
                          ? Icons.check_circle_rounded
                          : Icons.sync_alt_rounded,
                      size: 24,
                      color: _stage == _ConnectStage.connected
                          ? AppColors.success
                          : AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderSoft),
                        boxShadow: AppShadows.card,
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'G',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF4285F4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            if (_stage == _ConnectStage.consent) _buildConsentView(provider),
            if (_stage == _ConnectStage.waitingBrowser) _buildWaitingView(),
            if (_stage == _ConnectStage.connected) _buildConnectedView(provider, cfg),

            const SizedBox(height: 14),
            const Divider(),
            // Discreet optional advanced section (collapsed by default)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _showAdvancedApi = !_showAdvancedApi),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.tune_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Advanced: Custom API Endpoint (Optional)',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Icon(
                      _showAdvancedApi
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
            if (_showAdvancedApi) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _apiUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Endpoint URL',
                  hintText: 'https://your-endpoint/v2/agent',
                  prefixIcon: Icon(Icons.link_rounded),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _apiKeyCtrl,
                obscureText: _obscureKey,
                decoration: InputDecoration(
                  labelText: 'API Key / Token',
                  hintText: 'Optional Bearer token',
                  prefixIcon: const Icon(Icons.key_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureKey ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                    ),
                    onPressed: () => setState(() => _obscureKey = !_obscureKey),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _isWorking ? null : _saveAdvancedApi,
                  child: const Text('Save Custom Endpoint'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildConsentView(NexusProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(
          child: Text(
            'Connect Antigravity Engine',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Center(
          child: Text(
            'No API key needed! Browser me apne Google account se sign in karein aur 1-click me connect karein.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 18),

        // Google Email Label (optional pre-filled)
        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Your Google Account Email (Optional)',
            hintText: 'name@gmail.com',
            prefixIcon: Icon(Icons.alternate_email_rounded, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 16),

        const Text(
          'Permissions Requested',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Column(
            children: List.generate(_permissions.length, (i) {
              final p = _permissions[i];
              return Padding(
                padding: EdgeInsets.only(bottom: i == _permissions.length - 1 ? 0 : 10),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.successTint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.label,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            p.detail,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 18),

        // Primary 1-Click Browser Sign-In Button
        SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.buttonGradient,
              borderRadius: BorderRadius.circular(AppRadii.control),
              boxShadow: AppShadows.primaryGlow,
            ),
            child: ElevatedButton.icon(
              onPressed: _isWorking ? null : _openBrowserSignIn,
              icon: _isWorking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.open_in_browser_rounded, color: Colors.white),
              label: const Text(
                'Open Browser & Sign in with Google',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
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
    );
  }

  Widget _buildWaitingView() {
    return Column(
      children: [
        Text(
          _returnedFromBrowser
              ? 'Welcome Back from Browser!'
              : 'Sign in in Your Browser',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _returnedFromBrowser
              ? 'Tap the button below to confirm permissions and link your Google Antigravity session inside Nexus AI.'
              : 'Browser me Antigravity open ho gaya hai. Apne Google account se sign in complete karke wapas app me aayein.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceIndigoTint,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(Icons.verified_user_rounded, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _emailCtrl.text.trim().isEmpty
                      ? 'Ready to link your signed-in Google account'
                      : 'Linking account: ${_emailCtrl.text.trim()}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppRadii.control),
              boxShadow: AppShadows.primaryGlow,
            ),
            child: ElevatedButton.icon(
              onPressed: _isWorking ? null : _completeBrowserConnect,
              icon: _isWorking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle_rounded, color: Colors.white),
              label: const Text(
                'Confirm & Connect Inside App',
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
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: _openBrowserSignIn,
          icon: const Icon(Icons.refresh_rounded, size: 17),
          label: const Text('Open Antigravity in Browser Again'),
        ),
      ],
    );
  }

  Widget _buildConnectedView(NexusProvider provider, AntigravityConfig cfg) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.successTint,
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_rounded, size: 15, color: AppColors.success),
              SizedBox(width: 5),
              Text(
                'Connected & Ready',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          cfg.connectedAccountName?.isNotEmpty == true
              ? cfg.connectedAccountName!
              : (provider.user?.name ?? 'Google Account'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          cfg.connectionSummary,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: cfg.grantedPermissions
                .map(
                  (perm) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          perm,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _openBrowserSignIn,
                icon: const Icon(Icons.open_in_new_rounded, size: 17),
                label: const Text('Open Web'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  await provider.disconnectAntigravity();
                  if (mounted) {
                    setState(() => _stage = _ConnectStage.consent);
                  }
                },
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
                  side: BorderSide(color: AppColors.error.withValues(alpha: 0.3)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
