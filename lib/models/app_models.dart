import 'dart:convert';

enum MessageRole { user, assistant, system }

enum AttachmentKind { photo, document, code }

enum ConnectorCategory { code, deploy, database, custom }

enum CustomConnectorType { apiKey, webhook, mcpServer }

enum MemoryCategory { personalPreferences, projectContext, techStack }

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.provider,
    this.avatarInitials,
  });

  final String id;
  final String name;
  final String email;
  final String provider; // google, github, email, guest
  final String? avatarInitials;

  String get initials {
    if (avatarInitials != null && avatarInitials!.trim().isNotEmpty) {
      return avatarInitials!.trim().toUpperCase();
    }
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'N';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'provider': provider,
    'avatarInitials': avatarInitials,
  };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String? ?? 'user_default',
    name: json['name'] as String? ?? 'Nexus Developer',
    email: json['email'] as String? ?? 'dev@nexusai.app',
    provider: json['provider'] as String? ?? 'email',
    avatarInitials: json['avatarInitials'] as String?,
  );
}

class AntigravityConfig {
  const AntigravityConfig({
    this.isConnected = false,
    this.endpointUrl = 'https://antigravity.google',
    this.apiKey = '',
    this.sessionId = 'ag-session-v2',
    this.activeModel = 'Antigravity Agent v2.0',
    this.demoMode = false,
    this.authMethod = 'browser_google',
    this.connectedAccountEmail,
    this.connectedAccountName,
    this.grantedPermissions = const [
      'Google Account Profile',
      'Workspace & Chat Sync',
      'Agent Task Execution',
      'One-Click Dev Connectors',
    ],
  });

  final bool isConnected;
  final String endpointUrl;
  final String apiKey;
  final String sessionId;
  final String activeModel;
  final bool demoMode;
  final String authMethod; // browser_google, api_key, sandbox
  final String? connectedAccountEmail;
  final String? connectedAccountName;
  final List<String> grantedPermissions;

  bool get hasLiveEndpoint =>
      authMethod == 'api_key' &&
      !demoMode &&
      endpointUrl.trim().startsWith('http') &&
      apiKey.trim().isNotEmpty;

  String get connectionSummary {
    if (!isConnected) return 'Not connected';
    if (authMethod == 'browser_google' &&
        (connectedAccountEmail?.isNotEmpty ?? false)) {
      return connectedAccountEmail!;
    }
    if (hasLiveEndpoint) return 'Custom API connected';
    return 'Browser session ready';
  }

  AntigravityConfig copyWith({
    bool? isConnected,
    String? endpointUrl,
    String? apiKey,
    String? sessionId,
    String? activeModel,
    bool? demoMode,
    String? authMethod,
    String? connectedAccountEmail,
    String? connectedAccountName,
    List<String>? grantedPermissions,
  }) {
    return AntigravityConfig(
      isConnected: isConnected ?? this.isConnected,
      endpointUrl: endpointUrl ?? this.endpointUrl,
      apiKey: apiKey ?? this.apiKey,
      sessionId: sessionId ?? this.sessionId,
      activeModel: activeModel ?? this.activeModel,
      demoMode: demoMode ?? this.demoMode,
      authMethod: authMethod ?? this.authMethod,
      connectedAccountEmail:
          connectedAccountEmail ?? this.connectedAccountEmail,
      connectedAccountName: connectedAccountName ?? this.connectedAccountName,
      grantedPermissions: grantedPermissions ?? this.grantedPermissions,
    );
  }

  Map<String, dynamic> toJson() => {
    'isConnected': isConnected,
    'endpointUrl': endpointUrl,
    'apiKey': apiKey,
    'sessionId': sessionId,
    'activeModel': activeModel,
    'demoMode': demoMode,
    'authMethod': authMethod,
    'connectedAccountEmail': connectedAccountEmail,
    'connectedAccountName': connectedAccountName,
    'grantedPermissions': grantedPermissions,
  };

  factory AntigravityConfig.fromJson(Map<String, dynamic> json) =>
      AntigravityConfig(
        isConnected: json['isConnected'] as bool? ?? false,
        endpointUrl:
            json['endpointUrl'] as String? ?? 'https://antigravity.google',
        apiKey: json['apiKey'] as String? ?? '',
        sessionId: json['sessionId'] as String? ?? 'ag-session-v2',
        activeModel: json['activeModel'] as String? ?? 'Antigravity Agent v2.0',
        demoMode: json['demoMode'] as bool? ?? false,
        authMethod: json['authMethod'] as String? ?? 'browser_google',
        connectedAccountEmail: json['connectedAccountEmail'] as String?,
        connectedAccountName: json['connectedAccountName'] as String?,
        grantedPermissions: ((json['grantedPermissions'] as List?) ??
                const [
                  'Google Account Profile',
                  'Workspace & Chat Sync',
                  'Agent Task Execution',
                  'One-Click Dev Connectors',
                ])
            .map((e) => e.toString())
            .toList(),
      );
}

class MessageAttachment {
  const MessageAttachment({
    required this.id,
    required this.name,
    required this.kind,
    this.path,
    this.sizeBytes,
  });

  final String id;
  final String name;
  final AttachmentKind kind;
  final String? path;
  final int? sizeBytes;

  String get formattedSize {
    if (sizeBytes == null || sizeBytes! <= 0) return 'Attached';
    if (sizeBytes! < 1024) return '${sizeBytes!} B';
    if (sizeBytes! < 1024 * 1024) {
      return '${(sizeBytes! / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes! / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'kind': kind.name,
    'path': path,
    'sizeBytes': sizeBytes,
  };

  factory MessageAttachment.fromJson(Map<String, dynamic> json) =>
      MessageAttachment(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'attachment',
        kind: AttachmentKind.values.firstWhere(
          (e) => e.name == json['kind'],
          orElse: () => AttachmentKind.document,
        ),
        path: json['path'] as String?,
        sizeBytes: json['sizeBytes'] as int?,
      );
}

class AgentTaskInfo {
  const AgentTaskInfo({
    required this.title,
    required this.status,
    this.isRunning = false,
    this.commandPreview,
  });

  final String title;
  final String status; // running, completed, failed
  final bool isRunning;
  final String? commandPreview;

  AgentTaskInfo copyWith({
    String? title,
    String? status,
    bool? isRunning,
    String? commandPreview,
  }) {
    return AgentTaskInfo(
      title: title ?? this.title,
      status: status ?? this.status,
      isRunning: isRunning ?? this.isRunning,
      commandPreview: commandPreview ?? this.commandPreview,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'status': status,
    'isRunning': isRunning,
    'commandPreview': commandPreview,
  };

  factory AgentTaskInfo.fromJson(Map<String, dynamic> json) => AgentTaskInfo(
    title: json['title'] as String? ?? 'Agent task',
    status: json['status'] as String? ?? 'completed',
    isRunning: json['isRunning'] as bool? ?? false,
    commandPreview: json['commandPreview'] as String?,
  );
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.attachments = const [],
    this.agentTask,
    this.modelLabel,
  });

  final String id;
  final MessageRole role;
  final String content;
  final DateTime timestamp;
  final List<MessageAttachment> attachments;
  final AgentTaskInfo? agentTask;
  final String? modelLabel;

  ChatMessage copyWith({
    String? id,
    MessageRole? role,
    String? content,
    DateTime? timestamp,
    List<MessageAttachment>? attachments,
    AgentTaskInfo? agentTask,
    String? modelLabel,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      role: role ?? this.role,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      attachments: attachments ?? this.attachments,
      agentTask: agentTask ?? this.agentTask,
      modelLabel: modelLabel ?? this.modelLabel,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role.name,
    'content': content,
    'timestamp': timestamp.toIso8601String(),
    'attachments': attachments.map((e) => e.toJson()).toList(),
    'agentTask': agentTask?.toJson(),
    'modelLabel': modelLabel,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'] as String? ?? '',
    role: MessageRole.values.firstWhere(
      (e) => e.name == json['role'],
      orElse: () => MessageRole.assistant,
    ),
    content: json['content'] as String? ?? '',
    timestamp:
        DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
    attachments: ((json['attachments'] as List?) ?? [])
        .map((e) => MessageAttachment.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    agentTask: json['agentTask'] is Map
        ? AgentTaskInfo.fromJson(Map<String, dynamic>.from(json['agentTask']))
        : null,
    modelLabel: json['modelLabel'] as String?,
  );
}

class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
  });

  final String id;
  final String title;
  final DateTime updatedAt;
  final List<ChatMessage> messages;

  Conversation copyWith({
    String? id,
    String? title,
    DateTime? updatedAt,
    List<ChatMessage>? messages,
  }) {
    return Conversation(
      id: id ?? this.id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'updatedAt': updatedAt.toIso8601String(),
    'messages': messages.map((e) => e.toJson()).toList(),
  };

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? 'New Chat',
    updatedAt:
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    messages: ((json['messages'] as List?) ?? [])
        .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}

class MemoryItem {
  const MemoryItem({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.enabled = true,
  });

  final String id;
  final String title;
  final String content;
  final MemoryCategory category;
  final bool enabled;

  String get categoryLabel {
    switch (category) {
      case MemoryCategory.personalPreferences:
        return 'Personal Preferences';
      case MemoryCategory.projectContext:
        return 'Project Context';
      case MemoryCategory.techStack:
        return 'Tech Stack';
    }
  }

  MemoryItem copyWith({
    String? id,
    String? title,
    String? content,
    MemoryCategory? category,
    bool? enabled,
  }) {
    return MemoryItem(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'category': category.name,
    'enabled': enabled,
  };

  factory MemoryItem.fromJson(Map<String, dynamic> json) => MemoryItem(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? 'Memory',
    content: json['content'] as String? ?? '',
    category: MemoryCategory.values.firstWhere(
      (e) => e.name == json['category'],
      orElse: () => MemoryCategory.personalPreferences,
    ),
    enabled: json['enabled'] as bool? ?? true,
  );
}

class ConnectorItem {
  const ConnectorItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.connected = false,
    this.isCustom = false,
    this.customType,
    this.endpointUrl,
    this.apiKey,
    this.authUrl,
    this.permissions = const [],
    this.connectedAccount,
  });

  final String id;
  final String name;
  final String description;
  final ConnectorCategory category;
  final bool connected;
  final bool isCustom;
  final CustomConnectorType? customType;
  final String? endpointUrl;
  final String? apiKey;
  final String? authUrl;
  final List<String> permissions;
  final String? connectedAccount;

  String get categoryLabel {
    switch (category) {
      case ConnectorCategory.code:
        return 'Code';
      case ConnectorCategory.deploy:
        return 'Deploy';
      case ConnectorCategory.database:
        return 'Database';
      case ConnectorCategory.custom:
        return 'Custom';
    }
  }

  ConnectorItem copyWith({
    String? id,
    String? name,
    String? description,
    ConnectorCategory? category,
    bool? connected,
    bool? isCustom,
    CustomConnectorType? customType,
    String? endpointUrl,
    String? apiKey,
    String? authUrl,
    List<String>? permissions,
    String? connectedAccount,
  }) {
    return ConnectorItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      connected: connected ?? this.connected,
      isCustom: isCustom ?? this.isCustom,
      customType: customType ?? this.customType,
      endpointUrl: endpointUrl ?? this.endpointUrl,
      apiKey: apiKey ?? this.apiKey,
      authUrl: authUrl ?? this.authUrl,
      permissions: permissions ?? this.permissions,
      connectedAccount: connectedAccount ?? this.connectedAccount,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category.name,
    'connected': connected,
    'isCustom': isCustom,
    'customType': customType?.name,
    'endpointUrl': endpointUrl,
    'apiKey': apiKey,
    'authUrl': authUrl,
    'permissions': permissions,
    'connectedAccount': connectedAccount,
  };

  factory ConnectorItem.fromJson(Map<String, dynamic> json) => ConnectorItem(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? 'Connector',
    description: json['description'] as String? ?? '',
    category: ConnectorCategory.values.firstWhere(
      (e) => e.name == json['category'],
      orElse: () => ConnectorCategory.custom,
    ),
    connected: json['connected'] as bool? ?? false,
    isCustom: json['isCustom'] as bool? ?? false,
    customType: json['customType'] != null
        ? CustomConnectorType.values.firstWhere(
            (e) => e.name == json['customType'],
            orElse: () => CustomConnectorType.apiKey,
          )
        : null,
    endpointUrl: json['endpointUrl'] as String?,
    apiKey: json['apiKey'] as String?,
    authUrl: json['authUrl'] as String?,
    permissions: ((json['permissions'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList(),
    connectedAccount: json['connectedAccount'] as String?,
  );
}

class VoiceSettings {
  const VoiceSettings({
    this.localeId = 'hi-IN',
    this.localeLabel = 'Nexus AI - Hindi & English Natural',
    this.gender = 'Female',
    this.speechSpeed = 1.0,
    this.wakeWordEnabled = false,
  });

  final String localeId;
  final String localeLabel;
  final String gender; // Male, Female
  final double speechSpeed; // 0.8 to 2.0
  final bool wakeWordEnabled;

  VoiceSettings copyWith({
    String? localeId,
    String? localeLabel,
    String? gender,
    double? speechSpeed,
    bool? wakeWordEnabled,
  }) {
    return VoiceSettings(
      localeId: localeId ?? this.localeId,
      localeLabel: localeLabel ?? this.localeLabel,
      gender: gender ?? this.gender,
      speechSpeed: speechSpeed ?? this.speechSpeed,
      wakeWordEnabled: wakeWordEnabled ?? this.wakeWordEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
    'localeId': localeId,
    'localeLabel': localeLabel,
    'gender': gender,
    'speechSpeed': speechSpeed,
    'wakeWordEnabled': wakeWordEnabled,
  };

  factory VoiceSettings.fromJson(Map<String, dynamic> json) => VoiceSettings(
    localeId: json['localeId'] as String? ?? 'hi-IN',
    localeLabel:
        json['localeLabel'] as String? ?? 'Nexus AI - Hindi & English Natural',
    gender: json['gender'] as String? ?? 'Female',
    speechSpeed: ((json['speechSpeed'] as num?)?.toDouble() ?? 1.0).clamp(
      0.8,
      2.0,
    ),
    wakeWordEnabled: json['wakeWordEnabled'] as bool? ?? false,
  );
}

enum TerminalLineType { command, info, success, warning, error, output }

class TerminalEntry {
  const TerminalEntry({
    required this.text,
    required this.type,
    required this.timestamp,
  });

  final String text;
  final TerminalLineType type;
  final DateTime timestamp;
}

class VirtualFile {
  const VirtualFile({
    required this.path,
    required this.name,
    required this.isDirectory,
    this.content = '',
    this.depth = 0,
  });

  final String path;
  final String name;
  final bool isDirectory;
  final String content;
  final int depth;
}

String encodeJsonList<T>(List<T> items, Map<String, dynamic> Function(T) toMap) {
  return jsonEncode(items.map(toMap).toList());
}

List<T> decodeJsonList<T>(
  String? raw,
  T Function(Map<String, dynamic>) fromMap,
) {
  if (raw == null || raw.isEmpty) return [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded
          .whereType<Map>()
          .map((e) => fromMap(Map<String, dynamic>.from(e)))
          .toList();
    }
  } catch (_) {}
  return [];
}
