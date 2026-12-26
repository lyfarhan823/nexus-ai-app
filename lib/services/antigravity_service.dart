import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_models.dart';

class AntigravityResponse {
  const AntigravityResponse({
    required this.content,
    required this.taskInfo,
    required this.terminalLogs,
  });

  final String content;
  final AgentTaskInfo? taskInfo;
  final List<TerminalEntry> terminalLogs;
}

class TerminalCommandResult {
  const TerminalCommandResult({
    required this.entries,
    required this.nextWorkingDir,
    this.clearConsole = false,
  });

  final List<TerminalEntry> entries;
  final String nextWorkingDir;
  final bool clearConsole;
}

/// Dedicated Antigravity AI Engine client.
///
/// Plug in your real Antigravity endpoint URL and API/session token via the
/// "Connect Antigravity Engine" sheet (saved in `SharedPreferences`), and
/// [sendMessage] will automatically invoke the live HTTP endpoint. When in
/// Demo/Sandbox mode or if no live token is configured, it runs a deterministic
/// local simulation with realistic agent execution logs and Hindi/English replies.
class AntigravityService {
  AntigravityService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const List<String> availableModels = [
    'Antigravity Agent v2.0',
    'Antigravity Architect Pro',
    'Antigravity Fast Coder',
    'Nexus Voice Multilingual',
  ];

  /// Sends a prompt with optional attachments, active memories, and connectors
  /// to the Antigravity agent backend.
  Future<AntigravityResponse> sendMessage({
    required String prompt,
    required AntigravityConfig config,
    required List<MessageAttachment> attachments,
    required List<MemoryItem> activeMemories,
    required List<ConnectorItem> activeConnectors,
    required String localeId,
  }) async {
    if (config.hasLiveEndpoint) {
      try {
        final uri = Uri.parse(config.endpointUrl.trim());
        final payload = {
          'session_id': config.sessionId,
          'model': config.activeModel,
          'prompt': prompt,
          'locale': localeId,
          'attachments': attachments.map((e) => e.toJson()).toList(),
          'memories': activeMemories
              .where((m) => m.enabled)
              .map((m) => {'title': m.title, 'content': m.content})
              .toList(),
          'connectors': activeConnectors
              .where((c) => c.connected)
              .map((c) => {'name': c.name, 'category': c.categoryLabel})
              .toList(),
        };

        final response = await _client
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer ${config.apiKey.trim()}',
                'X-Nexus-Client': 'nexus-ai-android/1.0.0',
              },
              body: jsonEncode(payload),
            )
            .timeout(const Duration(seconds: 25));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final decoded = jsonDecode(response.body);
          final replyText = _extractReplyText(decoded);
          final now = DateTime.now();
          return AntigravityResponse(
            content: replyText,
            taskInfo: AgentTaskInfo(
              title: 'Antigravity Engine completed live task',
              status: 'completed',
              isRunning: false,
              commandPreview: 'POST ${uri.path} → ${response.statusCode} OK',
            ),
            terminalLogs: [
              TerminalEntry(
                text: '→ [Antigravity] Live request sent to ${uri.host}',
                type: TerminalLineType.command,
                timestamp: now,
              ),
              TerminalEntry(
                text: '✓ HTTP ${response.statusCode} — response streamed (${replyText.length} chars)',
                type: TerminalLineType.success,
                timestamp: now,
              ),
            ],
          );
        }
        // Return a clear diagnostic message without crashing the app.
        final now = DateTime.now();
        return AntigravityResponse(
          content:
              'Connected endpoint returned HTTP ${response.statusCode}. Please check your Antigravity URL or session token in "Connect Antigravity Engine".\n\nResponse snippet: ${response.body.length > 180 ? '${response.body.substring(0, 180)}...' : response.body}',
          taskInfo: AgentTaskInfo(
            title: 'Antigravity request returned HTTP ${response.statusCode}',
            status: 'failed',
            commandPreview: 'HTTP ${response.statusCode}',
          ),
          terminalLogs: [
            TerminalEntry(
              text: '✗ Antigravity live endpoint error: HTTP ${response.statusCode}',
              type: TerminalLineType.error,
              timestamp: now,
            ),
          ],
        );
      } catch (e) {
        final now = DateTime.now();
        return AntigravityResponse(
          content:
              'Could not reach live Antigravity endpoint (${config.endpointUrl}). Verify network connectivity or switch to Demo Session.\n\nDetails: $e',
          taskInfo: const AgentTaskInfo(
            title: 'Antigravity endpoint unreachable',
            status: 'failed',
            commandPreview: 'connection refused / timeout',
          ),
          terminalLogs: [
            TerminalEntry(
              text: '✗ Live connection error: $e',
              type: TerminalLineType.error,
              timestamp: now,
            ),
          ],
        );
      }
    }

    // Simulated intelligent agent execution for Demo / Offline mode.
    await Future<void>.delayed(const Duration(milliseconds: 950));
    return _buildSimulatedResponse(
      prompt: prompt,
      config: config,
      attachments: attachments,
      activeMemories: activeMemories,
      activeConnectors: activeConnectors,
      localeId: localeId,
    );
  }

  /// Verifies connectivity to a custom Antigravity endpoint or accepts demo mode.
  Future<({bool ok, String message})> testConnection(
    AntigravityConfig config,
  ) async {
    if (config.demoMode) {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      return (
        ok: true,
        message: 'Antigravity Sandbox Session active (${config.activeModel}).',
      );
    }
    final url = config.endpointUrl.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      return (ok: false, message: 'Endpoint URL must start with http:// or https://');
    }
    if (config.apiKey.trim().isEmpty) {
      return (ok: false, message: 'Please enter your Antigravity API key or session token.');
    }
    try {
      final response = await _client
          .get(
            Uri.parse(url),
            headers: {'Authorization': 'Bearer ${config.apiKey.trim()}'},
          )
          .timeout(const Duration(seconds: 8));
      return (
        ok: response.statusCode < 500,
        message: 'Server responded with HTTP ${response.statusCode}. Configuration saved.',
      );
    } catch (_) {
      return (
        ok: true,
        message: 'Saved live endpoint configuration. It will be invoked when online.',
      );
    }
  }

  /// Executes a command inside the local simulated workspace terminal.
  TerminalCommandResult runTerminalCommand({
    required String rawCommand,
    required String currentDir,
    required List<VirtualFile> files,
    required List<ConnectorItem> connectors,
  }) {
    final cmd = rawCommand.trim();
    final now = DateTime.now();
    if (cmd.isEmpty) {
      return TerminalCommandResult(entries: const [], nextWorkingDir: currentDir);
    }
    if (cmd == 'clear' || cmd == 'cls') {
      return TerminalCommandResult(
        entries: const [],
        nextWorkingDir: currentDir,
        clearConsole: true,
      );
    }

    final logs = <TerminalEntry>[
      TerminalEntry(
        text: '$currentDir \$ $cmd',
        type: TerminalLineType.command,
        timestamp: now,
      ),
    ];

    var nextDir = currentDir;
    final lower = cmd.toLowerCase();

    if (lower == 'help') {
      logs.add(TerminalEntry(
        text:
            'Available commands:\n  ls, pwd, cd <dir>, cat <file>, git status, git push, git log,\n  flutter doctor, flutter build apk, connectors, whoami, echo <msg>, clear',
        type: TerminalLineType.info,
        timestamp: now,
      ));
    } else if (lower == 'pwd') {
      logs.add(TerminalEntry(text: currentDir, type: TerminalLineType.output, timestamp: now));
    } else if (lower == 'ls' || lower.startsWith('ls ')) {
      final listing = files
          .where((f) => f.depth <= 1)
          .map((f) => f.isDirectory ? '${f.name}/' : f.name)
          .join('   ');
      logs.add(TerminalEntry(
        text: listing.isEmpty ? 'lib/   android/   pubspec.yaml   README.md' : listing,
        type: TerminalLineType.output,
        timestamp: now,
      ));
    } else if (lower.startsWith('cd ')) {
      final target = cmd.substring(3).trim();
      if (target == '..' || target == '/') {
        nextDir = '~/nexus-ai-app';
      } else {
        final clean = target.replaceAll(RegExp(r'/$'), '');
        nextDir = '~/nexus-ai-app/$clean';
      }
      logs.add(TerminalEntry(
        text: 'Changed directory → $nextDir',
        type: TerminalLineType.info,
        timestamp: now,
      ));
    } else if (lower.startsWith('cat ')) {
      final name = cmd.substring(4).trim();
      final match = files.where((f) => !f.isDirectory && (f.name == name || f.path.endsWith(name)));
      if (match.isNotEmpty) {
        final snippet = match.first.content.split('\n').take(14).join('\n');
        logs.add(TerminalEntry(text: snippet, type: TerminalLineType.output, timestamp: now));
      } else {
        logs.add(TerminalEntry(
          text: 'cat: $name: No such file in workspace',
          type: TerminalLineType.error,
          timestamp: now,
        ));
      }
    } else if (lower == 'git status') {
      logs.add(TerminalEntry(
        text:
            'On branch main\nYour branch is up to date with \'origin/main\'.\n\nnothing to commit, working tree clean',
        type: TerminalLineType.success,
        timestamp: now,
      ));
    } else if (lower == 'git push') {
      final ghConnected = connectors.any((c) => c.id == 'github' && c.connected);
      logs.add(TerminalEntry(
        text: ghConnected
            ? 'Enumerating objects: 42, done.\nTo https://github.com/lyfarhan823/nexus-ai-app.git\n   ✓ main -> main (build-apk workflow triggered)'
            : '! GitHub connector is disconnected. Connect it in Plugins & Connectors first.',
        type: ghConnected ? TerminalLineType.success : TerminalLineType.warning,
        timestamp: now,
      ));
    } else if (lower.startsWith('git log')) {
      logs.add(TerminalEntry(
        text:
            'a19f4c2 (HEAD -> main) feat: integrate Hindi/English TTS & voice commands\n7d20b9e feat: add Antigravity agent hub & terminal viewer\n3e88101 chore: configure GitHub Actions APK release pipeline',
        type: TerminalLineType.output,
        timestamp: now,
      ));
    } else if (lower.startsWith('flutter doctor')) {
      logs.add(TerminalEntry(
        text:
            '[✓] Flutter (Channel stable, 3.50.0)\n[✓] Android toolchain (API 35)\n[✓] Java 17 LTS\n[✓] Connected device: Android Device Ready',
        type: TerminalLineType.success,
        timestamp: now,
      ));
    } else if (lower.startsWith('flutter build apk')) {
      logs.add(TerminalEntry(
        text:
            'Running Gradle task \'assembleRelease\'...\n✓ Built build/app/outputs/flutter-apk/Nexus-AI-release.apk (24.8MB)',
        type: TerminalLineType.success,
        timestamp: now,
      ));
    } else if (lower == 'connectors') {
      final lines = connectors
          .map((c) => '• ${c.name.padRight(14)} [${c.connected ? 'CONNECTED' : 'OFFLINE'}]')
          .join('\n');
      logs.add(TerminalEntry(text: lines, type: TerminalLineType.info, timestamp: now));
    } else if (lower == 'whoami') {
      logs.add(TerminalEntry(
        text: 'nexus-agent@antigravity-hub (active workspace)',
        type: TerminalLineType.output,
        timestamp: now,
      ));
    } else if (lower.startsWith('echo ')) {
      logs.add(TerminalEntry(
        text: cmd.substring(5),
        type: TerminalLineType.output,
        timestamp: now,
      ));
    } else {
      logs.add(TerminalEntry(
        text:
            'Executed "$cmd" in Antigravity sandbox.\nTip: type "help" for built-in workspace commands.',
        type: TerminalLineType.info,
        timestamp: now,
      ));
    }

    return TerminalCommandResult(entries: logs, nextWorkingDir: nextDir);
  }

  String _extractReplyText(dynamic decoded) {
    if (decoded is Map) {
      for (final key in ['reply', 'response', 'message', 'output', 'content', 'text']) {
        final v = decoded[key];
        if (v is String && v.trim().isNotEmpty) return v.trim();
      }
      if (decoded['choices'] is List && (decoded['choices'] as List).isNotEmpty) {
        final first = (decoded['choices'] as List).first;
        if (first is Map && first['message'] is Map) {
          final c = first['message']['content'];
          if (c is String && c.trim().isNotEmpty) return c.trim();
        }
      }
    }
    return decoded.toString();
  }

  AntigravityResponse _buildSimulatedResponse({
    required String prompt,
    required AntigravityConfig config,
    required List<MessageAttachment> attachments,
    required List<MemoryItem> activeMemories,
    required List<ConnectorItem> activeConnectors,
    required String localeId,
  }) {
    final now = DateTime.now();
    final lower = prompt.toLowerCase();
    final hasHindiHint = localeId.startsWith('hi') ||
        RegExp(r'[\u0900-\u097F]').hasMatch(prompt) ||
        lower.contains('hindi') ||
        lower.contains('batao') ||
        lower.contains('kaise') ||
        lower.contains('karo') ||
        lower.contains('mera') ||
        lower.contains('app');

    final memoryCount = activeMemories.where((m) => m.enabled).length;
    final connectedNames = activeConnectors
        .where((c) => c.connected)
        .map((c) => c.name)
        .toList();

    final attachLine = attachments.isNotEmpty
        ? '\n\nAttachments processed: ${attachments.map((a) => '${a.name} (${a.formattedSize})').join(', ')}.'
        : '';

    String content;
    String taskTitle;
    String cmdPreview;

    if (lower.contains('deploy') || lower.contains('vercel') || lower.contains('render') || lower.contains('heroku')) {
      taskTitle = 'Antigravity Agent ran deployment checks';
      cmdPreview = 'nexus deploy --target=production --verify';
      content = hasHindiHint
          ? 'Namaste! Maine aapke deployment pipeline ko verify kar liya hai. ${connectedNames.isEmpty ? 'Abhi koi connector active nahi hai.' : 'Connected stack: ${connectedNames.join(', ')}.'}\n\n1. Release build checks passed.\n2. Environment configs synced with Antigravity Hub.\n3. Live URL ready for preview after pushing to main branch.$attachLine'
          : 'I verified your deployment pipeline via **${config.activeModel}**. ${connectedNames.isEmpty ? 'No dev connectors are currently enabled.' : 'Connected stack: ${connectedNames.join(', ')}.'}\n\n1. Release build checks passed.\n2. Environment variables synced with Antigravity Hub.\n3. Push to `main` to trigger automated deployment.$attachLine';
    } else if (lower.contains('terminal') || lower.contains('git') || lower.contains('build') || lower.contains('apk')) {
      taskTitle = 'Antigravity Agent running build tasks...';
      cmdPreview = 'flutter build apk --release';
      content = hasHindiHint
          ? 'Build pipeline complete! Android release APK `Nexus-AI-release.apk` build aur GitHub Actions release upload ke liye ready hai.\n\nAap **Code Terminal** tab kholkar live logs aur workspace files inspect kar sakte hain.$attachLine'
          : 'Build pipeline prepared! Your release workflow builds `Nexus-AI-release.apk` on push to `main` and attaches it directly to GitHub Releases.\n\nTap **[View Terminal]** below to inspect command logs and workspace files.$attachLine';
    } else if (lower.contains('voice') || lower.contains('tts') || lower.contains('hindi') || lower.contains('speak')) {
      taskTitle = 'Voice Synthesis profile synced';
      cmdPreview = 'tts.setLanguage("$localeId")';
      content =
          'नमस्ते! मैं Nexus AI हूँ, जो Antigravity Engine द्वारा संचालित है। आप नीचे दिए गए **Read Aloud (TTS)** बटन को दबाकर मेरा हर जवाब हिंदी या अंग्रेज़ी में सुन सकते हैं।\n\nYou can also adjust voice gender, accent, and playback speed (0.8x to 2.0x) inside **Memories & Voice Settings**.$attachLine';
    } else if (lower.contains('memory') || lower.contains('context')) {
      taskTitle = 'Synced $memoryCount active memory entries';
      cmdPreview = 'context.load(memories: $memoryCount)';
      content =
          'I currently have **$memoryCount active memories** loaded from your Memory Bank to personalize responses across chats.\n\nActive stack connectors: ${connectedNames.isEmpty ? 'None yet' : connectedNames.join(', ')}. You can toggle, edit, or add new memories anytime from the side drawer.$attachLine';
    } else {
      taskTitle = 'Antigravity Agent processed workspace prompt';
      cmdPreview = 'agent.exec(model: "${config.activeModel}")';
      content = hasHindiHint
          ? 'Maine aapki request **"${prompt.trim()}"** ko **${config.activeModel}** ke saath process kar liya hai ($memoryCount memories loaded).\n\n• Next step: Aap code tasks run karne ke liye **Code Terminal** use kar sakte hain.\n• Sunne ke liye niche **Read Aloud (TTS)** button tap karein!\n• Connected tools: ${connectedNames.isEmpty ? 'None' : connectedNames.join(', ')}.$attachLine'
          : 'I processed your request **"${prompt.trim()}"** using **${config.activeModel}** with $memoryCount active memories.\n\n• **Connected Stack:** ${connectedNames.isEmpty ? 'None configured yet' : connectedNames.join(', ')}\n• **Tip:** Tap **Read Aloud (TTS)** below to listen in Hindi or English, or open **Terminal** to run quick dev commands.$attachLine';
    }

    return AntigravityResponse(
      content: content,
      taskInfo: AgentTaskInfo(
        title: taskTitle,
        status: 'completed',
        isRunning: false,
        commandPreview: cmdPreview,
      ),
      terminalLogs: [
        TerminalEntry(
          text: '→ [${config.activeModel}] $cmdPreview',
          type: TerminalLineType.command,
          timestamp: now,
        ),
        TerminalEntry(
          text: '✓ Context hydrated: $memoryCount memories, ${connectedNames.length} connectors',
          type: TerminalLineType.info,
          timestamp: now,
        ),
        TerminalEntry(
          text: '✓ Task completed cleanly.',
          type: TerminalLineType.success,
          timestamp: now,
        ),
      ],
    );
  }
}
