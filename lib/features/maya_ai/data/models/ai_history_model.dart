enum AiHistoryType { chat, insight, tool }

enum AiHistoryStatus { completed, failed, inProgress }

class AiHistoryEntry {
  final String id;
  final AiHistoryType type;
  final String title;
  final String userId;
  final String userName;
  final DateTime timestamp;
  final AiHistoryStatus status;
  final String? details;
  final String? referenceId; // conversationId, insightId, toolRunId

  const AiHistoryEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.userId,
    required this.userName,
    required this.timestamp,
    required this.status,
    this.details,
    this.referenceId,
  });

  factory AiHistoryEntry.fromJson(Map<String, dynamic> json) {
    AiHistoryType type;
    switch (json['type'] as String? ?? 'chat') {
      case 'insight':
        type = AiHistoryType.insight;
        break;
      case 'tool':
        type = AiHistoryType.tool;
        break;
      default:
        type = AiHistoryType.chat;
    }

    AiHistoryStatus status;
    switch (json['status'] as String? ?? 'completed') {
      case 'failed':
        status = AiHistoryStatus.failed;
        break;
      case 'inProgress':
        status = AiHistoryStatus.inProgress;
        break;
      default:
        status = AiHistoryStatus.completed;
    }

    return AiHistoryEntry(
      id: json['id'] as String? ?? '',
      type: type,
      title: json['title'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? 'Unknown',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
      status: status,
      details: json['details'] as String?,
      referenceId: json['referenceId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'userId': userId,
        'userName': userName,
        'timestamp': timestamp.toIso8601String(),
        'status': status.name,
        'details': details,
        'referenceId': referenceId,
      };
}

class AiSystemStatus {
  final AiEngineStatus engineStatus;
  final AiEngineStatus apiStatus;
  final AiEngineStatus databaseStatus;
  final DateTime? lastSuccessfulConnection;
  final String? currentError;
  final String version;

  const AiSystemStatus({
    required this.engineStatus,
    required this.apiStatus,
    required this.databaseStatus,
    this.lastSuccessfulConnection,
    this.currentError,
    required this.version,
  });

  factory AiSystemStatus.fromJson(Map<String, dynamic> json) {
    return AiSystemStatus(
      engineStatus: AiEngineStatus.fromString(json['engineStatus'] as String? ?? 'connected'),
      apiStatus: AiEngineStatus.fromString(json['apiStatus'] as String? ?? 'connected'),
      databaseStatus: AiEngineStatus.fromString(json['databaseStatus'] as String? ?? 'connected'),
      lastSuccessfulConnection: json['lastSuccessfulConnection'] != null
          ? DateTime.tryParse(json['lastSuccessfulConnection'] as String)
          : null,
      currentError: json['currentError'] as String?,
      version: json['version'] as String? ?? '1.0.0',
    );
  }
}

enum AiEngineStatusType { connected, connecting, degraded, offline, error }

class AiEngineStatus {
  final AiEngineStatusType type;
  final String label;
  final String? message;

  const AiEngineStatus({
    required this.type,
    required this.label,
    this.message,
  });

  factory AiEngineStatus.fromString(String status) {
    switch (status) {
      case 'connected':
        return const AiEngineStatus(type: AiEngineStatusType.connected, label: 'Connected');
      case 'connecting':
        return const AiEngineStatus(type: AiEngineStatusType.connecting, label: 'Connecting');
      case 'degraded':
        return const AiEngineStatus(type: AiEngineStatusType.degraded, label: 'Degraded');
      case 'offline':
        return const AiEngineStatus(type: AiEngineStatusType.offline, label: 'Offline');
      case 'error':
        return const AiEngineStatus(type: AiEngineStatusType.error, label: 'Error');
      default:
        return const AiEngineStatus(type: AiEngineStatusType.connected, label: 'Connected');
    }
  }
}
