import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/app_models.dart';
import '../services/antigravity_service.dart';
import '../services/attachment_service.dart';
import '../services/storage_service.dart';
import '../services/stt_service.dart';
import '../services/tts_service.dart';

/// Central state controller for Nexus AI.
class NexusProvider extends ChangeNotifier {
  NexusProvider({
    StorageService? storage,
    AntigravityService? antigravity,
    TtsService? tts,
    SttService? stt,
    AttachmentService? attachments,
  }) : _storage = storage ?? StorageService(),
       _antigravity = antigravity ?? AntigravityService(),
       tts = tts ?? TtsService(),
       stt = stt ?? SttService(),
       attachments = attachments ?? AttachmentService();

  final StorageService _storage;
  final AntigravityService _antigravity;
  final TtsService tts;
  final SttService stt;
  final AttachmentService attachments;
  final Uuid _uuid = const Uuid();

  bool _isReady = false;
  bool _isSending = false;
  int _selectedNavIndex = 0; // 0: Chat, 1: Terminal, 2: Connectors, 3: Memories & Voice, 4: Settings
  String _currentWorkingDir = '~/nexus-ai-app';
  final List<String> _commandHistory = [];
  int _historyCursor = -1;

  AuthUser? _user;
  AntigravityConfig _antigravityConfig = const AntigravityConfig();
  List<Conversation> _conversations = [];
  String _activeConversationId = '';
  List<MemoryItem> _memories = [];
  List<ConnectorItem> _connectors = [];
  VoiceSettings _voiceSettings = const VoiceSettings();
  final List<MessageAttachment> _pendingAttachments = [];
  List<TerminalEntry> _terminalLogs = [];
  List<VirtualFile> _workspaceFiles = [];
  VirtualFile? _selectedFile;
  Map<String, String> _savedApiKeys = {};

  bool get isReady => _isReady;
  bool get isSending => _isSending;
  int get selectedNavIndex => _selectedNavIndex;
  AuthUser? get user => _user;
  bool get isAuthenticated => _user != null;
  AntigravityConfig get antigravityConfig => _antigravityConfig;
  List<Conversation> get conversations => List.unmodifiable(_conversations);
  String get activeConversationId => _activeConversationId;
  List<MemoryItem> get memories => List.unmodifiable(_memories);
  List<ConnectorItem> get connectors => List.unmodifiable(_connectors);
  VoiceSettings get voiceSettings => _voiceSettings;
  List<MessageAttachment> get pendingAttachments =>
      List.unmodifiable(_pendingAttachments);
  List<TerminalEntry> get terminalLogs => List.unmodifiable(_terminalLogs);
  List<VirtualFile> get workspaceFiles => List.unmodifiable(_workspaceFiles);
  VirtualFile? get selectedFile => _selectedFile;
  String get currentWorkingDir => _currentWorkingDir;
  Map<String, String> get savedApiKeys => Map.unmodifiable(_savedApiKeys);

  Conversation get activeConversation {
    return _conversations.firstWhere(
      (c) => c.id == _activeConversationId,
      orElse: () => _conversations.first,
    );
  }

  List<String> get availableModels => AntigravityService.availableModels;

  Future<void> init() async {
    await _storage.init();
    _user = _storage.loadUser();
    _antigravityConfig = _storage.loadAntigravityConfig();
    _voiceSettings = _storage.loadVoiceSettings();
    _savedApiKeys = _storage.loadApiKeys();

    final savedConvs = _storage.loadConversations();
    if (savedConvs.isNotEmpty) {
      _conversations = savedConvs;
    } else {
      _conversations = _seedConversations();
      await _storage.saveConversations(_conversations);
    }

    final savedActiveId = _storage.loadActiveConversationId();
    if (savedActiveId != null &&
        _conversations.any((c) => c.id == savedActiveId)) {
      _activeConversationId = savedActiveId;
    } else {
      _activeConversationId = _conversations.first.id;
    }

    final savedMemories = _storage.loadMemories();
    if (savedMemories.isNotEmpty) {
      _memories = savedMemories;
    } else {
      _memories = _seedMemories();
      await _storage.saveMemories(_memories);
    }

    final savedConnectors = _storage.loadConnectors();
    if (savedConnectors.isNotEmpty) {
      _connectors = savedConnectors;
    } else {
      _connectors = _seedConnectors();
      await _storage.saveConnectors(_connectors);
    }

    _workspaceFiles = _seedWorkspaceFiles();
    _selectedFile = _workspaceFiles.firstWhere(
      (f) => !f.isDirectory,
      orElse: () => _workspaceFiles.first,
    );
    _terminalLogs = _seedTerminalLogs();

    _isReady = true;
    notifyListeners();
  }

  void setNavIndex(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }

  // ---- Auth ----
  Future<void> signInWithProvider({
    required String provider,
    String? email,
    String? displayName,
  }) async {
    final name = displayName ??
        switch (provider) {
          'google' => 'Farhan Khan',
          'github' => 'lyfarhan823',
          _ => (email != null && email.contains('@'))
              ? email.split('@').first
              : 'Nexus Builder',
        };
    final resolvedEmail = email ??
        switch (provider) {
          'google' => 'farhan@nexusai.app',
          'github' => 'lyfarhan823@users.noreply.github.com',
          _ => 'dev@nexusai.app',
        };

    _user = AuthUser(
      id: _uuid.v4(),
      name: name,
      email: resolvedEmail,
      provider: provider,
    );
    await _storage.saveUser(_user);
    _selectedNavIndex = 0;
    notifyListeners();
  }

  Future<void> signOut() async {
    await tts.stop();
    await stt.stopListening();
    _user = null;
    await _storage.saveUser(null);
    notifyListeners();
  }

  // ---- Antigravity Engine ----
  Future<void> connectAntigravityWithBrowser({
    required String email,
    required String displayName,
    required List<String> grantedPermissions,
    bool alsoSignInUser = false,
  }) async {
    final cleanEmail = email.trim().isEmpty ? 'user@gmail.com' : email.trim();
    final cleanName = displayName.trim().isEmpty
        ? cleanEmail.split('@').first
        : displayName.trim();

    _antigravityConfig = _antigravityConfig.copyWith(
      isConnected: true,
      demoMode: false,
      authMethod: 'browser_google',
      connectedAccountEmail: cleanEmail,
      connectedAccountName: cleanName,
      grantedPermissions: grantedPermissions,
      sessionId: 'ag-google-${DateTime.now().millisecondsSinceEpoch}',
    );
    await _storage.saveAntigravityConfig(_antigravityConfig);

    if (alsoSignInUser || _user == null) {
      _user = AuthUser(
        id: _uuid.v4(),
        name: cleanName,
        email: cleanEmail,
        provider: 'google',
      );
      await _storage.saveUser(_user);
    }

    _terminalLogs.add(
      TerminalEntry(
        text: '✓ Antigravity connected via Google Browser Sign-In ($cleanEmail)',
        type: TerminalLineType.success,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  Future<void> disconnectAntigravity() async {
    _antigravityConfig = _antigravityConfig.copyWith(
      isConnected: false,
      connectedAccountEmail: '',
      connectedAccountName: '',
    );
    await _storage.saveAntigravityConfig(_antigravityConfig);
    notifyListeners();
  }

  Future<({bool ok, String message})> saveAntigravityConfig(
    AntigravityConfig config,
  ) async {
    final result = await _antigravity.testConnection(config);
    if (result.ok) {
      _antigravityConfig = config.copyWith(
        isConnected: true,
        authMethod: config.demoMode ? 'sandbox' : 'api_key',
      );
      await _storage.saveAntigravityConfig(_antigravityConfig);
      if (config.apiKey.trim().isNotEmpty) {
        await _storage.saveApiKey('antigravity_api_key', config.apiKey);
        _savedApiKeys = _storage.loadApiKeys();
      }
      _terminalLogs.add(
        TerminalEntry(
          text:
              '✓ Antigravity Engine synced: ${_antigravityConfig.activeModel} (${_antigravityConfig.demoMode ? 'Sandbox' : 'Live API'})',
          type: TerminalLineType.success,
          timestamp: DateTime.now(),
        ),
      );
      notifyListeners();
    }
    return result;
  }

  Future<void> switchModel(String model) async {
    _antigravityConfig = _antigravityConfig.copyWith(activeModel: model);
    await _storage.saveAntigravityConfig(_antigravityConfig);
    notifyListeners();
  }

  // ---- Conversations & Messaging ----
  Future<void> createNewChat() async {
    final conv = Conversation(
      id: _uuid.v4(),
      title: 'New Chat',
      updatedAt: DateTime.now(),
      messages: [
        ChatMessage(
          id: _uuid.v4(),
          role: MessageRole.assistant,
          content:
              'Hello! I am **Nexus AI**, powered by **${_antigravityConfig.activeModel}**.\n\nAap Hindi ya English me bolkar command de sakte hain, attachments bhej sakte hain, ya seedha Code Terminal open kar sakte hain.',
          timestamp: DateTime.now(),
          modelLabel: _antigravityConfig.activeModel,
        ),
      ],
    );
    _conversations.insert(0, conv);
    _activeConversationId = conv.id;
    _selectedNavIndex = 0;
    await _storage.saveConversations(_conversations);
    await _storage.saveActiveConversationId(conv.id);
    notifyListeners();
  }

  Future<void> selectConversation(String id) async {
    if (_conversations.any((c) => c.id == id)) {
      _activeConversationId = id;
      _selectedNavIndex = 0;
      await _storage.saveActiveConversationId(id);
      notifyListeners();
    }
  }

  Future<void> deleteConversation(String id) async {
    _conversations.removeWhere((c) => c.id == id);
    if (_conversations.isEmpty) {
      await createNewChat();
      return;
    }
    if (_activeConversationId == id) {
      _activeConversationId = _conversations.first.id;
      await _storage.saveActiveConversationId(_activeConversationId);
    }
    await _storage.saveConversations(_conversations);
    notifyListeners();
  }

  void addPendingAttachment(MessageAttachment attachment) {
    _pendingAttachments.add(attachment);
    notifyListeners();
  }

  void removePendingAttachment(String id) {
    _pendingAttachments.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if ((text.isEmpty && _pendingAttachments.isEmpty) || _isSending) return;

    final attachedCopy = List<MessageAttachment>.from(_pendingAttachments);
    _pendingAttachments.clear();

    final effectiveText =
        text.isNotEmpty ? text : 'Please analyze the attached file(s).';

    final userMsg = ChatMessage(
      id: _uuid.v4(),
      role: MessageRole.user,
      content: effectiveText,
      timestamp: DateTime.now(),
      attachments: attachedCopy,
    );

    final runningTaskId = _uuid.v4();
    final runningMsg = ChatMessage(
      id: runningTaskId,
      role: MessageRole.assistant,
      content: '',
      timestamp: DateTime.now(),
      modelLabel: _antigravityConfig.activeModel,
      agentTask: const AgentTaskInfo(
        title: 'Antigravity Agent running tasks...',
        status: 'running',
        isRunning: true,
        commandPreview: 'initializing workspace context',
      ),
    );

    _isSending = true;
    _appendMessageToActive(userMsg, updateTitleFrom: effectiveText);
    _appendMessageToActive(runningMsg);
    notifyListeners();

    final reply = await _antigravity.sendMessage(
      prompt: effectiveText,
      config: _antigravityConfig,
      attachments: attachedCopy,
      activeMemories: _memories,
      activeConnectors: _connectors,
      localeId: _voiceSettings.localeId,
    );

    final finalMsg = ChatMessage(
      id: runningTaskId,
      role: MessageRole.assistant,
      content: reply.content,
      timestamp: DateTime.now(),
      modelLabel: _antigravityConfig.activeModel,
      agentTask: reply.taskInfo,
    );

    _replaceMessageInActive(runningTaskId, finalMsg);
    _terminalLogs.addAll(reply.terminalLogs);
    _isSending = false;
    await _storage.saveConversations(_conversations);
    notifyListeners();
  }

  void _appendMessageToActive(ChatMessage msg, {String? updateTitleFrom}) {
    final idx =
        _conversations.indexWhere((c) => c.id == _activeConversationId);
    if (idx == -1) return;
    final current = _conversations[idx];
    String nextTitle = current.title;
    if (updateTitleFrom != null &&
        (current.title == 'New Chat' || current.messages.length <= 1)) {
      nextTitle = updateTitleFrom.length > 34
          ? '${updateTitleFrom.substring(0, 34)}...'
          : updateTitleFrom;
    }
    _conversations[idx] = current.copyWith(
      title: nextTitle,
      updatedAt: DateTime.now(),
      messages: [...current.messages, msg],
    );
  }

  void _replaceMessageInActive(String id, ChatMessage replacement) {
    final idx =
        _conversations.indexWhere((c) => c.id == _activeConversationId);
    if (idx == -1) return;
    final current = _conversations[idx];
    final nextMessages = current.messages
        .map((m) => m.id == id ? replacement : m)
        .toList();
    _conversations[idx] = current.copyWith(
      updatedAt: DateTime.now(),
      messages: nextMessages,
    );
  }

  // ---- Terminal & File Explorer ----
  void runTerminalCommand(String command) {
    final trimmed = command.trim();
    if (trimmed.isNotEmpty) {
      _commandHistory.add(trimmed);
      _historyCursor = _commandHistory.length;
    }
    final result = _antigravity.runTerminalCommand(
      rawCommand: command,
      currentDir: _currentWorkingDir,
      files: _workspaceFiles,
      connectors: _connectors,
    );
    if (result.clearConsole) {
      _terminalLogs = [];
    } else {
      _terminalLogs.addAll(result.entries);
    }
    _currentWorkingDir = result.nextWorkingDir;
    notifyListeners();
  }

  String? previousCommand() {
    if (_commandHistory.isEmpty) return null;
    _historyCursor = (_historyCursor - 1).clamp(0, _commandHistory.length - 1);
    return _commandHistory[_historyCursor];
  }

  String? nextCommand() {
    if (_commandHistory.isEmpty) return null;
    _historyCursor = (_historyCursor + 1).clamp(0, _commandHistory.length);
    if (_historyCursor >= _commandHistory.length) return '';
    return _commandHistory[_historyCursor];
  }

  void selectWorkspaceFile(VirtualFile file) {
    if (!file.isDirectory) {
      _selectedFile = file;
      notifyListeners();
    }
  }

  void addWorkspaceFile(String name, String content) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return;
    final newFile = VirtualFile(
      path: 'lib/$cleanName',
      name: cleanName,
      isDirectory: false,
      depth: 1,
      content: content.isEmpty
          ? '// Created inside Nexus AI Workspace\nvoid main() {}\n'
          : content,
    );
    _workspaceFiles.add(newFile);
    _selectedFile = newFile;
    _terminalLogs.add(
      TerminalEntry(
        text: '✓ Created file ${newFile.path}',
        type: TerminalLineType.success,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateWorkspaceFileContent(String path, String nextContent) {
    _workspaceFiles = _workspaceFiles
        .map(
          (f) => f.path == path
              ? VirtualFile(
                  path: f.path,
                  name: f.name,
                  isDirectory: f.isDirectory,
                  depth: f.depth,
                  content: nextContent,
                )
              : f,
        )
        .toList();
    _selectedFile = _workspaceFiles.firstWhere(
      (f) => f.path == path,
      orElse: () => _selectedFile!,
    );
    _terminalLogs.add(
      TerminalEntry(
        text: '✓ Saved changes to $path',
        type: TerminalLineType.success,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  // ---- Connectors ----
  Future<void> toggleConnector(String id) async {
    _connectors = _connectors
        .map((c) => c.id == id ? c.copyWith(connected: !c.connected) : c)
        .toList();
    await _storage.saveConnectors(_connectors);
    notifyListeners();
  }

  Future<void> setConnectorConnected({
    required String id,
    required bool connected,
    String? accountLabel,
  }) async {
    ConnectorItem? target;
    _connectors = _connectors.map((c) {
      if (c.id == id) {
        final updated = c.copyWith(
          connected: connected,
          connectedAccount: connected
              ? (accountLabel ?? _user?.email ?? c.connectedAccount ?? 'Linked Account')
              : '',
        );
        target = updated;
        return updated;
      }
      return c;
    }).toList();
    await _storage.saveConnectors(_connectors);
    if (target != null) {
      _terminalLogs.add(
        TerminalEntry(
          text: connected
              ? '✓ Connected ${target!.name} with ${target!.permissions.length} permissions'
              : '! Disconnected ${target!.name}',
          type: connected ? TerminalLineType.success : TerminalLineType.warning,
          timestamp: DateTime.now(),
        ),
      );
    }
    notifyListeners();
  }

  Future<void> addCustomConnector({
    required String name,
    required String description,
    required CustomConnectorType type,
    required String endpointUrl,
    required String apiKey,
  }) async {
    final item = ConnectorItem(
      id: _uuid.v4(),
      name: name.trim(),
      description: description.trim().isEmpty
          ? switch (type) {
              CustomConnectorType.apiKey => 'Custom API integration',
              CustomConnectorType.webhook => 'Webhook automation endpoint',
              CustomConnectorType.mcpServer => 'MCP Server tool bridge',
            }
          : description.trim(),
      category: ConnectorCategory.custom,
      connected: true,
      isCustom: true,
      customType: type,
      endpointUrl: endpointUrl.trim(),
      apiKey: apiKey.trim(),
    );
    _connectors.add(item);
    if (apiKey.trim().isNotEmpty) {
      await _storage.saveApiKey('connector_${item.id}', apiKey);
      _savedApiKeys = _storage.loadApiKeys();
    }
    await _storage.saveConnectors(_connectors);
    notifyListeners();
  }

  Future<void> deleteCustomConnector(String id) async {
    _connectors.removeWhere((c) => c.id == id && c.isCustom);
    await _storage.saveApiKey('connector_$id', '');
    _savedApiKeys = _storage.loadApiKeys();
    await _storage.saveConnectors(_connectors);
    notifyListeners();
  }

  // ---- Memories ----
  Future<void> toggleMemory(String id) async {
    _memories = _memories
        .map((m) => m.id == id ? m.copyWith(enabled: !m.enabled) : m)
        .toList();
    await _storage.saveMemories(_memories);
    notifyListeners();
  }

  Future<void> addMemory({
    required String title,
    required String content,
    required MemoryCategory category,
  }) async {
    _memories.insert(
      0,
      MemoryItem(
        id: _uuid.v4(),
        title: title.trim(),
        content: content.trim(),
        category: category,
        enabled: true,
      ),
    );
    await _storage.saveMemories(_memories);
    notifyListeners();
  }

  Future<void> updateMemory(MemoryItem updated) async {
    _memories = _memories
        .map((m) => m.id == updated.id ? updated : m)
        .toList();
    await _storage.saveMemories(_memories);
    notifyListeners();
  }

  Future<void> deleteMemory(String id) async {
    _memories.removeWhere((m) => m.id == id);
    await _storage.saveMemories(_memories);
    notifyListeners();
  }

  // ---- Voice Settings ----
  Future<void> updateVoiceSettings(VoiceSettings settings) async {
    _voiceSettings = settings;
    await _storage.saveVoiceSettings(settings);
    await tts.applySettings(settings);
    notifyListeners();
  }

  // ---- Seed Data ----
  List<Conversation> _seedConversations() {
    final now = DateTime.now();
    return [
      Conversation(
        id: 'conv-welcome',
        title: 'Nexus AI Workspace Setup',
        updatedAt: now,
        messages: [
          ChatMessage(
            id: 'msg-user-1',
            role: MessageRole.user,
            content: 'Prepare my Flutter Android workspace and check CI pipeline.',
            timestamp: now.subtract(const Duration(minutes: 4)),
          ),
          ChatMessage(
            id: 'msg-ai-1',
            role: MessageRole.assistant,
            content:
                'Hey! **Antigravity Agent v2.0** has initialized your **Nexus AI** workspace.\n\n• Hindi & English **Read Aloud (TTS)** is ready — tap the speaker bar below.\n• Voice commands (**Mic**) and file/code attachments are enabled.\n• GitHub Actions APK release pipeline is configured for `main`.',
            timestamp: now.subtract(const Duration(minutes: 3)),
            modelLabel: 'Antigravity Agent v2.0',
            agentTask: const AgentTaskInfo(
              title: 'Antigravity Agent completed build tasks',
              status: 'completed',
              isRunning: false,
              commandPreview: 'flutter pub get && analyze',
            ),
          ),
        ],
      ),
      Conversation(
        id: 'conv-deploy',
        title: 'Deploy Connectors Overview',
        updatedAt: now.subtract(const Duration(hours: 2)),
        messages: [
          ChatMessage(
            id: 'msg-deploy-1',
            role: MessageRole.assistant,
            content:
                'Your **GitHub** and **Vercel** connectors are active. You can also connect **Render**, **Heroku**, or add custom API/Webhook/MCP Server connectors anytime.',
            timestamp: now.subtract(const Duration(hours: 2)),
            modelLabel: 'Antigravity Agent v2.0',
          ),
        ],
      ),
    ];
  }

  List<MemoryItem> _seedMemories() => const [
    MemoryItem(
      id: 'mem-1',
      title: 'Personal Preferences',
      content: 'Prefer clean Light Mode UI, concise answers, and Hindi/English voice summaries.',
      category: MemoryCategory.personalPreferences,
      enabled: true,
    ),
    MemoryItem(
      id: 'mem-2',
      title: 'Project Context: Flutter/Python',
      content: 'Building Nexus AI Android app backed by Antigravity autonomous agent APIs.',
      category: MemoryCategory.projectContext,
      enabled: true,
    ),
    MemoryItem(
      id: 'mem-3',
      title: 'Tech Stack',
      content: 'Flutter 3.50, Dart, Provider, SharedPreferences, GitHub Actions CI/CD, Vercel & Render.',
      category: MemoryCategory.techStack,
      enabled: true,
    ),
  ];

  List<ConnectorItem> _seedConnectors() => const [
    ConnectorItem(
      id: 'github',
      name: 'GitHub',
      description: 'Repositories, pushes & APK CI builds',
      category: ConnectorCategory.code,
      connected: true,
      connectedAccount: 'lyfarhan823',
      authUrl: 'https://github.com/login',
      permissions: [
        'View and sync repositories',
        'Push code commits & branches',
        'Trigger GitHub Actions APK builds',
      ],
    ),
    ConnectorItem(
      id: 'vercel',
      name: 'Vercel',
      description: 'Instant web previews & production deploys',
      category: ConnectorCategory.deploy,
      connected: true,
      connectedAccount: 'farhan@nexusai.app',
      authUrl: 'https://vercel.com/login',
      permissions: [
        'Create preview & production deploys',
        'Read live URLs & build status',
        'Sync project environment settings',
      ],
    ),
    ConnectorItem(
      id: 'render',
      name: 'Render',
      description: 'Cloud workers, APIs & background bots',
      category: ConnectorCategory.deploy,
      connected: false,
      authUrl: 'https://dashboard.render.com/login',
      permissions: [
        'List web services & workers',
        'Trigger manual & auto deploys',
        'Inspect runtime build logs',
      ],
    ),
    ConnectorItem(
      id: 'heroku',
      name: 'Heroku',
      description: 'Managed dyno hosting & add-ons',
      category: ConnectorCategory.database,
      connected: false,
      authUrl: 'https://id.heroku.com/login',
      permissions: [
        'View apps & dyno status',
        'Manage releases & config vars',
        'Read application log streams',
      ],
    ),
  ];

  List<TerminalEntry> _seedTerminalLogs() {
    final now = DateTime.now();
    return [
      TerminalEntry(
        text: 'Running command: nexus init --engine antigravity-v2',
        type: TerminalLineType.command,
        timestamp: now.subtract(const Duration(minutes: 2)),
      ),
      TerminalEntry(
        text: 'Script status: Antigravity Hub connected (light-sandbox)',
        type: TerminalLineType.info,
        timestamp: now.subtract(const Duration(minutes: 2)),
      ),
      TerminalEntry(
        text: '✓ Flutter 3.50.0 toolchain verified (Java 17 LTS)',
        type: TerminalLineType.success,
        timestamp: now.subtract(const Duration(minutes: 1)),
      ),
      TerminalEntry(
        text: 'Agent ready. Type "help" or tap a quick action below.',
        type: TerminalLineType.output,
        timestamp: now,
      ),
    ];
  }

  List<VirtualFile> _seedWorkspaceFiles() => const [
    VirtualFile(path: 'lib', name: 'lib', isDirectory: true, depth: 0),
    VirtualFile(
      path: 'lib/main.dart',
      name: 'main.dart',
      isDirectory: false,
      depth: 1,
      content:
          "import 'package:material_ui/material_ui.dart';\n\nvoid main() {\n  runApp(const NexusAiApp());\n}\n",
    ),
    VirtualFile(
      path: 'lib/services/antigravity_service.dart',
      name: 'antigravity_service.dart',
      isDirectory: false,
      depth: 1,
      content:
          "class AntigravityService {\n  static const availableModels = [\n    'Antigravity Agent v2.0',\n    'Antigravity Architect Pro',\n  ];\n}\n",
    ),
    VirtualFile(path: 'android', name: 'android', isDirectory: true, depth: 0),
    VirtualFile(
      path: 'android/app/src/main/AndroidManifest.xml',
      name: 'AndroidManifest.xml',
      isDirectory: false,
      depth: 1,
      content:
          '<manifest>\n  <uses-permission android:name="android.permission.INTERNET" />\n  <uses-permission android:name="android.permission.RECORD_AUDIO" />\n</manifest>\n',
    ),
    VirtualFile(
      path: 'pubspec.yaml',
      name: 'pubspec.yaml',
      isDirectory: false,
      depth: 0,
      content:
          'name: nexus_ai\ndescription: Nexus AI Autonomous Agent Workspace\nversion: 1.0.0+1\n',
    ),
    VirtualFile(
      path: '.github/workflows/build-apk.yml',
      name: 'build-apk.yml',
      isDirectory: false,
      depth: 0,
      content:
          'name: Build & Release Nexus AI APK\non:\n  push:\n    branches: [main]\n  workflow_dispatch:\n',
    ),
  ];

  @override
  void dispose() {
    tts.dispose();
    super.dispose();
  }
}
