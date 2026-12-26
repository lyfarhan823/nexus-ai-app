import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/antigem_models.dart';
import '../services/antigem_storage.dart';

/// State controller for AntiGem-inspired Nexus AI v2.0 features.
class WorkspaceHubProvider extends ChangeNotifier {
  WorkspaceHubProvider({AntiGemStorage? storage})
      : _storage = storage ?? AntiGemStorage();

  final AntiGemStorage _storage;
  final Uuid _uuid = const Uuid();

  bool _isReady = false;
  bool _planMode = false;
  bool _vaultUnlocked = false;
  String _activeAgentId = 'antigravity';
  SecurityPreset _securityPreset = SecurityPreset.standard;
  RemoteBridgeConfig _remoteConfig = const RemoteBridgeConfig();
  List<AgentProfile> _agents = [];
  List<SavedAccount> _accounts = [];
  List<McpServerItem> _mcpServers = [];
  List<SkillItem> _skills = [];
  List<TeamMember> _teamMembers = [];
  List<ProjectCheckpoint> _checkpoints = [];
  List<NoteItem> _notes = [];
  List<TodoItem> _todos = [];
  List<VaultEntry> _vaultEntries = [];
  String? _vaultPin;

  // Simulated Git state for IDE Git tab
  final List<({String path, String status, String diff})> _gitChanges = [
    (
      path: 'lib/screens/chat_workspace_screen.dart',
      status: 'M',
      diff:
          '@@ -18,4 +18,7 @@\n-  final bool compact = false;\n+  final bool planMode = false;\n+  // Added inline approval & diff cards\n+  // Added slash command quick menu',
    ),
    (
      path: 'lib/screens/browser_screen.dart',
      status: 'A',
      diff:
          '@@ -0,0 +1,5 @@\n+class BrowserScreen extends StatefulWidget {\n+  // Real WebView preview + account linker\n+}',
    ),
    (
      path: 'pubspec.yaml',
      status: 'M',
      diff: '@@ -16,1 +16,1 @@\n-version: 1.1.0+2\n+version: 2.0.0+3',
    ),
  ];
  final List<String> _gitCommits = [
    '029da0e feat(v1.1.0): one-click Google browser connect & UI redesign',
    'adff129 fix(ci): use JDK 21 for AGP 9.3.1 lintVitalAnalyzeRelease',
    'd2b5c8c feat: initial Nexus AI Flutter Android workspace',
  ];

  bool get isReady => _isReady;
  bool get planMode => _planMode;
  bool get vaultUnlocked => _vaultUnlocked;
  bool get hasVaultPin => _vaultPin != null && _vaultPin!.isNotEmpty;
  String get activeAgentId => _activeAgentId;
  SecurityPreset get securityPreset => _securityPreset;
  RemoteBridgeConfig get remoteConfig => _remoteConfig;
  List<AgentProfile> get agents => List.unmodifiable(_agents);
  List<SavedAccount> get accounts => List.unmodifiable(_accounts);
  List<McpServerItem> get mcpServers => List.unmodifiable(_mcpServers);
  List<SkillItem> get skills => List.unmodifiable(_skills);
  List<TeamMember> get teamMembers => List.unmodifiable(_teamMembers);
  List<ProjectCheckpoint> get checkpoints => List.unmodifiable(_checkpoints);
  List<NoteItem> get notes => List.unmodifiable(_notes);
  List<TodoItem> get todos => List.unmodifiable(_todos);
  List<VaultEntry> get vaultEntries => List.unmodifiable(_vaultEntries);
  List<({String path, String status, String diff})> get gitChanges =>
      List.unmodifiable(_gitChanges);
  List<String> get gitCommits => List.unmodifiable(_gitCommits);

  AgentProfile get activeAgent => _agents.firstWhere(
    (a) => a.id == _activeAgentId,
    orElse: () => _agents.first,
  );

  Future<void> init() async {
    await _storage.init();
    _securityPreset = _storage.loadSecurityPreset();
    _remoteConfig = _storage.loadRemoteConfig();
    _vaultPin = _storage.loadVaultPin();

    final a = _storage.loadAgents();
    _agents = a.isNotEmpty ? a : _seedAgents();
    if (a.isEmpty) await _storage.saveAgents(_agents);

    final acc = _storage.loadAccounts();
    _accounts = acc.isNotEmpty ? acc : _seedAccounts();
    if (acc.isEmpty) await _storage.saveAccounts(_accounts);

    final m = _storage.loadMcpServers();
    _mcpServers = m.isNotEmpty ? m : _seedMcp();
    if (m.isEmpty) await _storage.saveMcpServers(_mcpServers);

    final s = _storage.loadSkills();
    _skills = s.isNotEmpty ? s : _seedSkills();
    if (s.isEmpty) await _storage.saveSkills(_skills);

    final t = _storage.loadTeamMembers();
    _teamMembers = t.isNotEmpty ? t : _seedTeams();
    if (t.isEmpty) await _storage.saveTeamMembers(_teamMembers);

    final c = _storage.loadCheckpoints();
    _checkpoints = c.isNotEmpty ? c : _seedCheckpoints();
    if (c.isEmpty) await _storage.saveCheckpoints(_checkpoints);

    final n = _storage.loadNotes();
    _notes = n.isNotEmpty ? n : _seedNotes();
    if (n.isEmpty) await _storage.saveNotes(_notes);

    final td = _storage.loadTodos();
    _todos = td.isNotEmpty ? td : _seedTodos();
    if (td.isEmpty) await _storage.saveTodos(_todos);

    final v = _storage.loadVault();
    _vaultEntries = v.isNotEmpty ? v : _seedVault();
    if (v.isEmpty) await _storage.saveVault(_vaultEntries);

    _isReady = true;
    notifyListeners();
  }

  // ---- Chat modes ----
  void togglePlanMode() {
    _planMode = !_planMode;
    notifyListeners();
  }

  void setPlanMode(bool value) {
    _planMode = value;
    notifyListeners();
  }

  // ---- Agents & Accounts ----
  void setActiveAgent(String id) {
    if (_agents.any((a) => a.id == id)) {
      _activeAgentId = id;
      notifyListeners();
    }
  }

  Future<void> toggleAgentEnabled(String id) async {
    _agents = _agents
        .map((a) => a.id == id ? a.copyWith(enabled: !a.enabled) : a)
        .toList();
    await _storage.saveAgents(_agents);
    notifyListeners();
  }

  Future<void> connectAgent(String id, {String? accountLabel}) async {
    _agents = _agents
        .map(
          (a) => a.id == id
              ? a.copyWith(
                  enabled: true,
                  connected: true,
                  accountLabel: accountLabel ?? 'Connected via Browser',
                )
              : a,
        )
        .toList();
    await _storage.saveAgents(_agents);
    notifyListeners();
  }

  Future<void> setSecurityPreset(SecurityPreset preset) async {
    _securityPreset = preset;
    await _storage.saveSecurityPreset(preset);
    notifyListeners();
  }

  Future<void> switchAccount(String id) async {
    _accounts = _accounts
        .map((acc) => acc.copyWith(isActive: acc.id == id))
        .toList();
    await _storage.saveAccounts(_accounts);
    notifyListeners();
  }

  Future<void> addSavedAccount({
    required String name,
    required String email,
    String planLabel = 'Google AI Plan',
  }) async {
    final next = SavedAccount(
      id: _uuid.v4(),
      name: name.trim(),
      email: email.trim(),
      planLabel: planLabel,
      isActive: true,
    );
    _accounts = [
      ..._accounts.map((a) => a.copyWith(isActive: false)),
      next,
    ];
    await _storage.saveAccounts(_accounts);
    notifyListeners();
  }

  Future<void> deleteAccount(String id) async {
    _accounts.removeWhere((a) => a.id == id);
    if (_accounts.isNotEmpty && !_accounts.any((a) => a.isActive)) {
      _accounts[0] = _accounts[0].copyWith(isActive: true);
    }
    await _storage.saveAccounts(_accounts);
    notifyListeners();
  }

  // ---- MCP Servers & Skills ----
  Future<void> toggleMcpServer(String id) async {
    _mcpServers = _mcpServers
        .map((m) => m.id == id ? m.copyWith(enabled: !m.enabled) : m)
        .toList();
    await _storage.saveMcpServers(_mcpServers);
    notifyListeners();
  }

  Future<void> toggleSkill(String id) async {
    _skills = _skills
        .map((s) => s.id == id ? s.copyWith(enabled: !s.enabled) : s)
        .toList();
    await _storage.saveSkills(_skills);
    notifyListeners();
  }

  Future<void> addCustomSkill({
    required String name,
    required String description,
  }) async {
    _skills.insert(
      0,
      SkillItem(
        id: _uuid.v4(),
        name: name.trim(),
        description: description.trim(),
        source: 'Custom',
        enabled: true,
      ),
    );
    await _storage.saveSkills(_skills);
    notifyListeners();
  }

  // ---- Teams ----
  Future<void> addTeamMember({
    required String name,
    required String role,
    required String agentId,
    required String memory,
    required int colorValue,
  }) async {
    _teamMembers.add(
      TeamMember(
        id: _uuid.v4(),
        name: name.trim(),
        role: role.trim(),
        agentId: agentId,
        memory: memory.trim(),
        colorValue: colorValue,
        routines: const ['Daily workspace summary'],
      ),
    );
    await _storage.saveTeamMembers(_teamMembers);
    notifyListeners();
  }

  Future<void> deleteTeamMember(String id) async {
    _teamMembers.removeWhere((m) => m.id == id);
    await _storage.saveTeamMembers(_teamMembers);
    notifyListeners();
  }

  // ---- Checkpoints ----
  Future<void> createCheckpoint({
    required String label,
    String changedPath = 'lib/main.dart',
    String diffSummary = '+14 / -3',
    bool isAuto = false,
  }) async {
    _checkpoints.insert(
      0,
      ProjectCheckpoint(
        id: _uuid.v4(),
        label: label.trim().isEmpty ? 'Workspace Snapshot' : label.trim(),
        createdAt: DateTime.now(),
        fileCount: 18,
        changedPath: changedPath,
        diffSummary: diffSummary,
        isAuto: isAuto,
      ),
    );
    if (_checkpoints.length > 25) {
      _checkpoints.removeLast();
    }
    await _storage.saveCheckpoints(_checkpoints);
    notifyListeners();
  }

  Future<void> deleteCheckpoint(String id) async {
    _checkpoints.removeWhere((c) => c.id == id);
    await _storage.saveCheckpoints(_checkpoints);
    notifyListeners();
  }

  // ---- Git Panel ----
  String commitGitChanges(String message) {
    final msg = message.trim();
    if (msg.isEmpty) return 'Enter a commit message first.';
    final shortHash = _uuid.v4().substring(0, 7);
    _gitCommits.insert(0, '$shortHash $msg');
    _gitChanges.clear();
    notifyListeners();
    return 'Committed $shortHash on main ($msg)';
  }

  // ---- Notes & To-Dos ----
  Future<void> addNote({required String title, required String body}) async {
    _notes.insert(
      0,
      NoteItem(
        id: _uuid.v4(),
        title: title.trim().isEmpty ? 'Quick Note' : title.trim(),
        body: body.trim(),
        updatedAt: DateTime.now(),
      ),
    );
    await _storage.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> togglePinNote(String id) async {
    _notes = _notes
        .map((n) => n.id == id ? n.copyWith(pinned: !n.pinned) : n)
        .toList();
    _notes.sort((a, b) => (b.pinned ? 1 : 0) - (a.pinned ? 1 : 0));
    await _storage.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _storage.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> addTodo(String text) async {
    if (text.trim().isEmpty) return;
    _todos.insert(0, TodoItem(id: _uuid.v4(), text: text.trim()));
    await _storage.saveTodos(_todos);
    notifyListeners();
  }

  Future<void> toggleTodo(String id) async {
    _todos = _todos
        .map((t) => t.id == id ? t.copyWith(done: !t.done) : t)
        .toList();
    await _storage.saveTodos(_todos);
    notifyListeners();
  }

  Future<void> deleteTodo(String id) async {
    _todos.removeWhere((t) => t.id == id);
    await _storage.saveTodos(_todos);
    notifyListeners();
  }

  // ---- Private Space Vault ----
  Future<void> setVaultPin(String pin) async {
    _vaultPin = pin.trim();
    _vaultUnlocked = true;
    await _storage.saveVaultPin(_vaultPin!);
    notifyListeners();
  }

  bool unlockVault(String pin) {
    if (_vaultPin == null || _vaultPin == pin.trim()) {
      _vaultUnlocked = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lockVault() {
    _vaultUnlocked = false;
    notifyListeners();
  }

  Future<void> addVaultEntry({
    required String label,
    required String value,
    required VaultItemType type,
    String note = '',
  }) async {
    _vaultEntries.insert(
      0,
      VaultEntry(
        id: _uuid.v4(),
        label: label.trim(),
        value: value.trim(),
        type: type,
        note: note.trim(),
      ),
    );
    await _storage.saveVault(_vaultEntries);
    notifyListeners();
  }

  Future<void> deleteVaultEntry(String id) async {
    _vaultEntries.removeWhere((v) => v.id == id);
    await _storage.saveVault(_vaultEntries);
    notifyListeners();
  }

  // ---- Remote Bridge ----
  Future<void> updateRemoteConfig(RemoteBridgeConfig cfg) async {
    _remoteConfig = cfg;
    await _storage.saveRemoteConfig(cfg);
    notifyListeners();
  }

  String exportBackupJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'Nexus AI v2.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'agents': _agents.map((e) => e.toJson()).toList(),
      'mcpServers': _mcpServers.map((e) => e.toJson()).toList(),
      'skills': _skills.map((e) => e.toJson()).toList(),
      'teams': _teamMembers.map((e) => e.toJson()).toList(),
      'notesCount': _notes.length,
      'todosCount': _todos.length,
      'checkpointsCount': _checkpoints.length,
    });
  }

  // ---- Seed Data ----
  List<AgentProfile> _seedAgents() => const [
    AgentProfile(
      id: 'antigravity',
      name: 'Antigravity',
      provider: 'Google',
      tagline: 'Google plan, live quota, security presets & cloud agents',
      defaultModel: 'Antigravity Agent v2.0',
      loginUrl: 'https://antigravity.google',
      enabled: true,
      connected: true,
      accountLabel: 'Google Browser Session',
      quotaUsed: 0.24,
      quotaLabel: '76% quota left • Resets in 4h',
    ),
    AgentProfile(
      id: 'claude',
      name: 'Claude Code',
      provider: 'Anthropic',
      tagline: 'Claude plan, Console, OpenRouter, Kimi, DeepSeek & GLM',
      defaultModel: 'Claude Sonnet 4.5',
      loginUrl: 'https://claude.ai',
      enabled: true,
      connected: false,
      quotaUsed: 0.0,
      quotaLabel: 'Tap to connect in browser',
    ),
    AgentProfile(
      id: 'opencode',
      name: 'OpenCode',
      provider: 'Open Source',
      tagline: '200+ providers, local Ollama/LM Studio & free models',
      defaultModel: 'OpenCode Free Tier',
      loginUrl: 'https://opencode.ai',
      enabled: true,
      connected: false,
      quotaUsed: 0.0,
      quotaLabel: 'No account needed',
    ),
    AgentProfile(
      id: 'codex',
      name: 'Codex',
      provider: 'OpenAI',
      tagline: 'ChatGPT account, plan mode, /review & queued messages',
      defaultModel: 'Codex o3 Mini',
      loginUrl: 'https://chatgpt.com',
      enabled: false,
      connected: false,
      quotaUsed: 0.0,
      quotaLabel: 'Enable to connect',
    ),
    AgentProfile(
      id: 'dsh',
      name: 'DeepSeek Harness',
      provider: 'DeepSeek',
      tagline: '24 built-in providers or custom OpenAI/Anthropic/Gemini URL',
      defaultModel: 'DeepSeek V3.2',
      loginUrl: 'https://platform.deepseek.com',
      enabled: false,
      connected: false,
      quotaUsed: 0.0,
      quotaLabel: 'Enable to connect',
    ),
  ];

  List<SavedAccount> _seedAccounts() => const [
    SavedAccount(
      id: 'acc-1',
      name: 'Farhan Khan',
      email: 'farhan@nexusai.app',
      planLabel: 'Google AI Pro',
      isActive: true,
    ),
  ];

  List<McpServerItem> _seedMcp() => const [
    McpServerItem(
      id: 'mcp-browser',
      name: 'Browser MCP',
      description: 'Preview apps, inspect pages & automate clicks',
      toolCount: 8,
      enabled: true,
    ),
    McpServerItem(
      id: 'mcp-terminal',
      name: 'Terminal MCP',
      description: 'Run shell commands, builds & inspect logs',
      toolCount: 6,
      enabled: true,
    ),
    McpServerItem(
      id: 'mcp-files',
      name: 'Files & Notes MCP',
      description: 'Read/edit workspace files, notes & to-do lists',
      toolCount: 7,
      enabled: true,
    ),
    McpServerItem(
      id: 'mcp-git',
      name: 'Git & GitHub MCP',
      description: 'Diffs, commits, pushes, PRs & Actions APK runs',
      toolCount: 9,
      enabled: true,
    ),
    McpServerItem(
      id: 'mcp-memory',
      name: 'Memory & Context MCP',
      description: 'Shared memory bank & global instructions across agents',
      toolCount: 4,
      enabled: true,
    ),
    McpServerItem(
      id: 'mcp-phone',
      name: 'Android Actions MCP',
      description: 'Voice commands, TTS playback & share intents',
      toolCount: 5,
      enabled: false,
    ),
  ];

  List<SkillItem> _seedSkills() => const [
    SkillItem(
      id: 'sk-flutter',
      name: 'Flutter Android Builder',
      description: 'Scaffolds clean Material UI, Gradle config & APK builds',
      source: 'Built-in',
      enabled: true,
    ),
    SkillItem(
      id: 'sk-voice',
      name: 'Hindi & EN Voice Mode',
      description: 'Natural Hinglish/Hindi replies tuned for TTS playback',
      source: 'Built-in',
      enabled: true,
    ),
    SkillItem(
      id: 'sk-ci',
      name: 'GitHub Actions APK CI',
      description: 'Auto-builds and publishes release APKs to GitHub Releases',
      source: 'GitHub',
      enabled: true,
    ),
    SkillItem(
      id: 'sk-review',
      name: 'PR & Diff Reviewer',
      description: 'Finds bugs, overflow issues & security flaws in diffs',
      source: 'Built-in',
      enabled: true,
    ),
    SkillItem(
      id: 'sk-design',
      name: 'Light Design System',
      description: 'Enforces rounded 24px cards & soft Indigo/Lavender palette',
      source: 'Custom',
      enabled: true,
    ),
  ];

  List<TeamMember> _seedTeams() => const [
    TeamMember(
      id: 'tm-arch',
      name: 'Aarav',
      role: 'Lead Architect',
      agentId: 'antigravity',
      memory: 'Designs clean Flutter modules & strictly Light Theme UI.',
      colorValue: 0xFF6366F1,
      routines: ['Plan features before coding', 'Check Gradle & SDK versions'],
    ),
    TeamMember(
      id: 'tm-rev',
      name: 'Maya',
      role: 'Code Reviewer',
      agentId: 'claude',
      memory: 'Reviews diffs for layout overflows, edge cases & security.',
      colorValue: 0xFF8B5CF6,
      routines: ['Audit every commit diff', 'Verify widget tests pass'],
    ),
    TeamMember(
      id: 'tm-ops',
      name: 'Kabir',
      role: 'DevOps & CI Engineer',
      agentId: 'opencode',
      memory: 'Maintains GitHub Actions APK builds & Vercel/Render deploys.',
      colorValue: 0xFF0EA5E9,
      routines: ['Verify APK release uploads', 'Monitor build logs'],
    ),
  ];

  List<ProjectCheckpoint> _seedCheckpoints() {
    final now = DateTime.now();
    return [
      ProjectCheckpoint(
        id: 'cp-1',
        label: 'Added AntiGem v2.0 workspace modules',
        createdAt: now.subtract(const Duration(minutes: 4)),
        fileCount: 24,
        changedPath: 'lib/screens/teams_screen.dart',
        diffSummary: '+342 / -12',
        isAuto: true,
      ),
      ProjectCheckpoint(
        id: 'cp-2',
        label: 'One-click Google browser connect (v1.1.0)',
        createdAt: now.subtract(const Duration(minutes: 45)),
        fileCount: 18,
        changedPath: 'lib/widgets/connect_engine_sheet.dart',
        diffSummary: '+218 / -94',
        isAuto: false,
      ),
    ];
  }

  List<NoteItem> _seedNotes() {
    final now = DateTime.now();
    return [
      NoteItem(
        id: 'note-1',
        title: 'Nexus AI Roadmap',
        body:
            'Keep strictly Light Mode (#F8FAFC / #6366F1 -> #8B5CF6). Priority: 1-click browser sign-in, Built-in WebView Browser, AI Teams, Jarvis Voice, Checkpoints & Private Space.',
        updatedAt: now.subtract(const Duration(minutes: 20)),
        pinned: true,
      ),
      NoteItem(
        id: 'note-2',
        title: 'Release Checklist',
        body:
            'Run flutter analyze, flutter test, push to main, verify GitHub Actions publishes Nexus-AI-release.apk.',
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
    ];
  }

  List<TodoItem> _seedTodos() => const [
    TodoItem(id: 'td-1', text: 'Connect GitHub & Vercel apps', done: true),
    TodoItem(id: 'td-2', text: 'Test Hindi Read Aloud (TTS) in Jarvis', done: false),
    TodoItem(id: 'td-3', text: 'Set 4-digit PIN inside Private Space', done: false),
  ];

  List<VaultEntry> _seedVault() => const [
    VaultEntry(
      id: 'v-1',
      label: 'GitHub Deploy Token (Example)',
      value: 'ghp_example_keep_secrets_here',
      type: VaultItemType.apiKey,
      note: 'Protected — never sent to AI agents',
    ),
  ];
}
