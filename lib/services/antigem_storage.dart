import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/antigem_models.dart';
import '../models/app_models.dart';

/// Persistence layer for AntiGem-inspired Nexus AI v2.0 features.
class AntiGemStorage {
  static const _kAgents = 'ag_agents';
  static const _kAccounts = 'ag_saved_accounts';
  static const _kMcp = 'ag_mcp_servers';
  static const _kSkills = 'ag_skills';
  static const _kTeams = 'ag_team_members';
  static const _kCheckpoints = 'ag_checkpoints';
  static const _kNotes = 'ag_notes';
  static const _kTodos = 'ag_todos';
  static const _kVault = 'ag_private_vault';
  static const _kVaultPin = 'ag_private_pin';
  static const _kRemote = 'ag_remote_bridge';
  static const _kSecurity = 'ag_security_preset';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _s => _prefs!;

  List<AgentProfile> loadAgents() =>
      decodeJsonList(_s.getString(_kAgents), AgentProfile.fromJson);
  Future<void> saveAgents(List<AgentProfile> items) =>
      _s.setString(_kAgents, encodeJsonList(items, (e) => e.toJson()));

  List<SavedAccount> loadAccounts() =>
      decodeJsonList(_s.getString(_kAccounts), SavedAccount.fromJson);
  Future<void> saveAccounts(List<SavedAccount> items) =>
      _s.setString(_kAccounts, encodeJsonList(items, (e) => e.toJson()));

  List<McpServerItem> loadMcpServers() =>
      decodeJsonList(_s.getString(_kMcp), McpServerItem.fromJson);
  Future<void> saveMcpServers(List<McpServerItem> items) =>
      _s.setString(_kMcp, encodeJsonList(items, (e) => e.toJson()));

  List<SkillItem> loadSkills() =>
      decodeJsonList(_s.getString(_kSkills), SkillItem.fromJson);
  Future<void> saveSkills(List<SkillItem> items) =>
      _s.setString(_kSkills, encodeJsonList(items, (e) => e.toJson()));

  List<TeamMember> loadTeamMembers() =>
      decodeJsonList(_s.getString(_kTeams), TeamMember.fromJson);
  Future<void> saveTeamMembers(List<TeamMember> items) =>
      _s.setString(_kTeams, encodeJsonList(items, (e) => e.toJson()));

  List<ProjectCheckpoint> loadCheckpoints() =>
      decodeJsonList(_s.getString(_kCheckpoints), ProjectCheckpoint.fromJson);
  Future<void> saveCheckpoints(List<ProjectCheckpoint> items) =>
      _s.setString(_kCheckpoints, encodeJsonList(items, (e) => e.toJson()));

  List<NoteItem> loadNotes() =>
      decodeJsonList(_s.getString(_kNotes), NoteItem.fromJson);
  Future<void> saveNotes(List<NoteItem> items) =>
      _s.setString(_kNotes, encodeJsonList(items, (e) => e.toJson()));

  List<TodoItem> loadTodos() =>
      decodeJsonList(_s.getString(_kTodos), TodoItem.fromJson);
  Future<void> saveTodos(List<TodoItem> items) =>
      _s.setString(_kTodos, encodeJsonList(items, (e) => e.toJson()));

  List<VaultEntry> loadVault() =>
      decodeJsonList(_s.getString(_kVault), VaultEntry.fromJson);
  Future<void> saveVault(List<VaultEntry> items) =>
      _s.setString(_kVault, encodeJsonList(items, (e) => e.toJson()));

  String? loadVaultPin() => _s.getString(_kVaultPin);
  Future<void> saveVaultPin(String pin) => _s.setString(_kVaultPin, pin);

  RemoteBridgeConfig loadRemoteConfig() {
    final raw = _s.getString(_kRemote);
    if (raw == null || raw.isEmpty) return const RemoteBridgeConfig();
    try {
      return RemoteBridgeConfig.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw)),
      );
    } catch (_) {
      return const RemoteBridgeConfig();
    }
  }

  Future<void> saveRemoteConfig(RemoteBridgeConfig cfg) =>
      _s.setString(_kRemote, jsonEncode(cfg.toJson()));

  SecurityPreset loadSecurityPreset() {
    final name = _s.getString(_kSecurity);
    return SecurityPreset.values.firstWhere(
      (e) => e.name == name,
      orElse: () => SecurityPreset.standard,
    );
  }

  Future<void> saveSecurityPreset(SecurityPreset preset) =>
      _s.setString(_kSecurity, preset.name);
}
