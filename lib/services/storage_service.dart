import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';

/// Local persistence layer backed by [SharedPreferences].
class StorageService {
  static const String _keyUser = 'nexus_auth_user';
  static const String _keyAntigravity = 'nexus_antigravity_config';
  static const String _keyConversations = 'nexus_conversations';
  static const String _keyActiveConversationId = 'nexus_active_conv_id';
  static const String _keyMemories = 'nexus_memories';
  static const String _keyConnectors = 'nexus_connectors';
  static const String _keyVoiceSettings = 'nexus_voice_settings';
  static const String _keyApiKeys = 'nexus_saved_api_keys';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _store {
    final p = _prefs;
    if (p == null) {
      throw StateError('StorageService.init() must be called before access.');
    }
    return p;
  }

  AuthUser? loadUser() {
    final raw = _store.getString(_keyUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AuthUser.fromJson(Map<String, dynamic>.from(jsonDecode(raw)));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(AuthUser? user) async {
    if (user == null) {
      await _store.remove(_keyUser);
    } else {
      await _store.setString(_keyUser, jsonEncode(user.toJson()));
    }
  }

  AntigravityConfig loadAntigravityConfig() {
    final raw = _store.getString(_keyAntigravity);
    if (raw == null || raw.isEmpty) return const AntigravityConfig();
    try {
      return AntigravityConfig.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw)),
      );
    } catch (_) {
      return const AntigravityConfig();
    }
  }

  Future<void> saveAntigravityConfig(AntigravityConfig config) async {
    await _store.setString(_keyAntigravity, jsonEncode(config.toJson()));
  }

  List<Conversation> loadConversations() {
    return decodeJsonList(
      _store.getString(_keyConversations),
      Conversation.fromJson,
    );
  }

  Future<void> saveConversations(List<Conversation> conversations) async {
    await _store.setString(
      _keyConversations,
      encodeJsonList(conversations, (e) => e.toJson()),
    );
  }

  String? loadActiveConversationId() =>
      _store.getString(_keyActiveConversationId);

  Future<void> saveActiveConversationId(String id) async {
    await _store.setString(_keyActiveConversationId, id);
  }

  List<MemoryItem> loadMemories() {
    return decodeJsonList(
      _store.getString(_keyMemories),
      MemoryItem.fromJson,
    );
  }

  Future<void> saveMemories(List<MemoryItem> memories) async {
    await _store.setString(
      _keyMemories,
      encodeJsonList(memories, (e) => e.toJson()),
    );
  }

  List<ConnectorItem> loadConnectors() {
    return decodeJsonList(
      _store.getString(_keyConnectors),
      ConnectorItem.fromJson,
    );
  }

  Future<void> saveConnectors(List<ConnectorItem> connectors) async {
    await _store.setString(
      _keyConnectors,
      encodeJsonList(connectors, (e) => e.toJson()),
    );
  }

  VoiceSettings loadVoiceSettings() {
    final raw = _store.getString(_keyVoiceSettings);
    if (raw == null || raw.isEmpty) return const VoiceSettings();
    try {
      return VoiceSettings.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw)),
      );
    } catch (_) {
      return const VoiceSettings();
    }
  }

  Future<void> saveVoiceSettings(VoiceSettings settings) async {
    await _store.setString(_keyVoiceSettings, jsonEncode(settings.toJson()));
  }

  Map<String, String> loadApiKeys() {
    final raw = _store.getString(_keyApiKeys);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return {};
  }

  Future<void> saveApiKey(String keyName, String value) async {
    final map = loadApiKeys();
    if (value.trim().isEmpty) {
      map.remove(keyName);
    } else {
      map[keyName] = value.trim();
    }
    await _store.setString(_keyApiKeys, jsonEncode(map));
  }
}
