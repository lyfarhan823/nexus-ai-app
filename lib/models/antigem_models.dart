/// Models bringing AntiGem's full multi-agent IDE feature set into Nexus AI.
library;

enum SecurityPreset { strict, standard, turbo }

enum VaultItemType { apiKey, password, twoFactor }

enum ApprovalStatus { pending, allowed, alwaysAllowed, denied }

class AgentProfile {
  const AgentProfile({
    required this.id,
    required this.name,
    required this.provider,
    required this.tagline,
    required this.defaultModel,
    required this.loginUrl,
    this.enabled = true,
    this.connected = false,
    this.accountLabel,
    this.quotaUsed = 0.28,
    this.quotaLabel = '72% quota remaining',
  });

  final String id; // antigravity, claude, opencode, codex, dsh
  final String name;
  final String provider;
  final String tagline;
  final String defaultModel;
  final String loginUrl;
  final bool enabled;
  final bool connected;
  final String? accountLabel;
  final double quotaUsed; // 0.0 to 1.0
  final String quotaLabel;

  AgentProfile copyWith({
    bool? enabled,
    bool? connected,
    String? accountLabel,
    double? quotaUsed,
    String? quotaLabel,
    String? defaultModel,
  }) {
    return AgentProfile(
      id: id,
      name: name,
      provider: provider,
      tagline: tagline,
      defaultModel: defaultModel ?? this.defaultModel,
      loginUrl: loginUrl,
      enabled: enabled ?? this.enabled,
      connected: connected ?? this.connected,
      accountLabel: accountLabel ?? this.accountLabel,
      quotaUsed: quotaUsed ?? this.quotaUsed,
      quotaLabel: quotaLabel ?? this.quotaLabel,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'provider': provider,
    'tagline': tagline,
    'defaultModel': defaultModel,
    'loginUrl': loginUrl,
    'enabled': enabled,
    'connected': connected,
    'accountLabel': accountLabel,
    'quotaUsed': quotaUsed,
    'quotaLabel': quotaLabel,
  };

  factory AgentProfile.fromJson(Map<String, dynamic> json) => AgentProfile(
    id: json['id'] as String? ?? 'antigravity',
    name: json['name'] as String? ?? 'Antigravity',
    provider: json['provider'] as String? ?? 'Google',
    tagline: json['tagline'] as String? ?? '',
    defaultModel: json['defaultModel'] as String? ?? 'Antigravity Agent v2.0',
    loginUrl: json['loginUrl'] as String? ?? 'https://antigravity.google',
    enabled: json['enabled'] as bool? ?? true,
    connected: json['connected'] as bool? ?? false,
    accountLabel: json['accountLabel'] as String?,
    quotaUsed: ((json['quotaUsed'] as num?)?.toDouble() ?? 0.2).clamp(0.0, 1.0),
    quotaLabel: json['quotaLabel'] as String? ?? 'Quota ready',
  );
}

class SavedAccount {
  const SavedAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.planLabel,
    this.isActive = false,
  });

  final String id;
  final String name;
  final String email;
  final String planLabel;
  final bool isActive;

  SavedAccount copyWith({bool? isActive, String? planLabel}) => SavedAccount(
    id: id,
    name: name,
    email: email,
    planLabel: planLabel ?? this.planLabel,
    isActive: isActive ?? this.isActive,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'planLabel': planLabel,
    'isActive': isActive,
  };

  factory SavedAccount.fromJson(Map<String, dynamic> json) => SavedAccount(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? 'Google Account',
    email: json['email'] as String? ?? '',
    planLabel: json['planLabel'] as String? ?? 'Standard Plan',
    isActive: json['isActive'] as bool? ?? false,
  );
}

class McpServerItem {
  const McpServerItem({
    required this.id,
    required this.name,
    required this.description,
    required this.toolCount,
    this.enabled = true,
  });

  final String id;
  final String name;
  final String description;
  final int toolCount;
  final bool enabled;

  McpServerItem copyWith({bool? enabled}) => McpServerItem(
    id: id,
    name: name,
    description: description,
    toolCount: toolCount,
    enabled: enabled ?? this.enabled,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'toolCount': toolCount,
    'enabled': enabled,
  };

  factory McpServerItem.fromJson(Map<String, dynamic> json) => McpServerItem(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? 'MCP Server',
    description: json['description'] as String? ?? '',
    toolCount: json['toolCount'] as int? ?? 1,
    enabled: json['enabled'] as bool? ?? true,
  );
}

class SkillItem {
  const SkillItem({
    required this.id,
    required this.name,
    required this.description,
    required this.source,
    this.enabled = true,
  });

  final String id;
  final String name;
  final String description;
  final String source; // Built-in, GitHub, Custom
  final bool enabled;

  SkillItem copyWith({bool? enabled}) => SkillItem(
    id: id,
    name: name,
    description: description,
    source: source,
    enabled: enabled ?? this.enabled,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'source': source,
    'enabled': enabled,
  };

  factory SkillItem.fromJson(Map<String, dynamic> json) => SkillItem(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? 'Skill',
    description: json['description'] as String? ?? '',
    source: json['source'] as String? ?? 'Built-in',
    enabled: json['enabled'] as bool? ?? true,
  );
}

class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.agentId,
    required this.memory,
    required this.colorValue,
    this.routines = const [],
  });

  final String id;
  final String name;
  final String role;
  final String agentId;
  final String memory;
  final int colorValue;
  final List<String> routines;

  TeamMember copyWith({
    String? name,
    String? role,
    String? agentId,
    String? memory,
    int? colorValue,
    List<String>? routines,
  }) => TeamMember(
    id: id,
    name: name ?? this.name,
    role: role ?? this.role,
    agentId: agentId ?? this.agentId,
    memory: memory ?? this.memory,
    colorValue: colorValue ?? this.colorValue,
    routines: routines ?? this.routines,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role,
    'agentId': agentId,
    'memory': memory,
    'colorValue': colorValue,
    'routines': routines,
  };

  factory TeamMember.fromJson(Map<String, dynamic> json) => TeamMember(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? 'Member',
    role: json['role'] as String? ?? 'Assistant',
    agentId: json['agentId'] as String? ?? 'antigravity',
    memory: json['memory'] as String? ?? '',
    colorValue: json['colorValue'] as int? ?? 0xFF6366F1,
    routines: ((json['routines'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList(),
  );
}

class ProjectCheckpoint {
  const ProjectCheckpoint({
    required this.id,
    required this.label,
    required this.createdAt,
    required this.fileCount,
    required this.changedPath,
    required this.diffSummary,
    this.isAuto = true,
  });

  final String id;
  final String label;
  final DateTime createdAt;
  final int fileCount;
  final String changedPath;
  final String diffSummary;
  final bool isAuto;

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'createdAt': createdAt.toIso8601String(),
    'fileCount': fileCount,
    'changedPath': changedPath,
    'diffSummary': diffSummary,
    'isAuto': isAuto,
  };

  factory ProjectCheckpoint.fromJson(Map<String, dynamic> json) =>
      ProjectCheckpoint(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? 'Snapshot',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        fileCount: json['fileCount'] as int? ?? 0,
        changedPath: json['changedPath'] as String? ?? 'lib/main.dart',
        diffSummary: json['diffSummary'] as String? ?? '+0 / -0',
        isAuto: json['isAuto'] as bool? ?? true,
      );
}

class NoteItem {
  const NoteItem({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.pinned = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool pinned;

  NoteItem copyWith({
    String? title,
    String? body,
    DateTime? updatedAt,
    bool? pinned,
  }) => NoteItem(
    id: id,
    title: title ?? this.title,
    body: body ?? this.body,
    updatedAt: updatedAt ?? this.updatedAt,
    pinned: pinned ?? this.pinned,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
    'pinned': pinned,
  };

  factory NoteItem.fromJson(Map<String, dynamic> json) => NoteItem(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? 'Untitled Note',
    body: json['body'] as String? ?? '',
    updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
        DateTime.now(),
    pinned: json['pinned'] as bool? ?? false,
  );
}

class TodoItem {
  const TodoItem({
    required this.id,
    required this.text,
    this.done = false,
  });

  final String id;
  final String text;
  final bool done;

  TodoItem copyWith({bool? done, String? text}) => TodoItem(
    id: id,
    text: text ?? this.text,
    done: done ?? this.done,
  );

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'done': done};

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
    id: json['id'] as String? ?? '',
    text: json['text'] as String? ?? '',
    done: json['done'] as bool? ?? false,
  );
}

class VaultEntry {
  const VaultEntry({
    required this.id,
    required this.label,
    required this.value,
    required this.type,
    this.note = '',
  });

  final String id;
  final String label;
  final String value;
  final VaultItemType type;
  final String note;

  String get typeLabel => switch (type) {
    VaultItemType.apiKey => 'API Key',
    VaultItemType.password => 'Password',
    VaultItemType.twoFactor => '2FA / TOTP',
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'value': value,
    'type': type.name,
    'note': note,
  };

  factory VaultEntry.fromJson(Map<String, dynamic> json) => VaultEntry(
    id: json['id'] as String? ?? '',
    label: json['label'] as String? ?? 'Secret',
    value: json['value'] as String? ?? '',
    type: VaultItemType.values.firstWhere(
      (e) => e.name == json['type'],
      orElse: () => VaultItemType.apiKey,
    ),
    note: json['note'] as String? ?? '',
  );
}

class RemoteBridgeConfig {
  const RemoteBridgeConfig({
    this.mode = 'local', // local, pc, server, cloud
    this.bridgeUrl = '',
    this.deviceName = 'My Android Phone',
    this.connected = false,
  });

  final String mode;
  final String bridgeUrl;
  final String deviceName;
  final bool connected;

  String get modeLabel => switch (mode) {
    'pc' => 'Connected to PC',
    'server' => 'VPS Server Mode',
    'cloud' => 'Cloud Agents',
    _ => 'On-Device Workspace',
  };

  RemoteBridgeConfig copyWith({
    String? mode,
    String? bridgeUrl,
    String? deviceName,
    bool? connected,
  }) => RemoteBridgeConfig(
    mode: mode ?? this.mode,
    bridgeUrl: bridgeUrl ?? this.bridgeUrl,
    deviceName: deviceName ?? this.deviceName,
    connected: connected ?? this.connected,
  );

  Map<String, dynamic> toJson() => {
    'mode': mode,
    'bridgeUrl': bridgeUrl,
    'deviceName': deviceName,
    'connected': connected,
  };

  factory RemoteBridgeConfig.fromJson(Map<String, dynamic> json) =>
      RemoteBridgeConfig(
        mode: json['mode'] as String? ?? 'local',
        bridgeUrl: json['bridgeUrl'] as String? ?? '',
        deviceName: json['deviceName'] as String? ?? 'My Android Phone',
        connected: json['connected'] as bool? ?? false,
      );
}
