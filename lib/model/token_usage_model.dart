class TokenUsageResponse {
  final bool success;
  final String message;
  final TokenUsageData data;

  TokenUsageResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory TokenUsageResponse.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      final dataMap = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : (json['summary'] != null || json['totals'] != null || json['tokenUsageOverTime'] != null || json['dailyData'] != null || json['logs'] != null
              ? json
              : <String, dynamic>{});
      return TokenUsageResponse(
        success: json['success'] == true || json['success'] == 'true',
        message: json['message']?.toString() ?? '',
        data: TokenUsageData.fromJson(dataMap),
      );
    }
    return TokenUsageResponse(
      success: false,
      message: 'Invalid response format',
      data: TokenUsageData.empty(),
    );
  }
}

int _toInt(dynamic val) {
  if (val == null) return 0;
  if (val is num) return val.toInt();
  if (val is String) return int.tryParse(val) ?? 0;
  return 0;
}

class OwnerModel {
  final String id;
  final String name;
  final String email;
  final String role;

  OwnerModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory OwnerModel.fromJson(Map<String, dynamic> json) {
    return OwnerModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
    );
  }
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
    );
  }
}

class TokenLogModel {
  final String id;
  final OwnerModel? owner;
  final UserModel? user;
  final String endpoint;
  final String model;

  final int promptTokenCount;
  final int candidatesTokenCount;
  final int totalTokenCount;
  final int thoughtsTokenCount;

  final String serviceTier;
  final int promptLength;
  final int responseLength;

  final String? error;
  final int? errorCode;
  final String? errorStatus;

  final bool success;
  final DateTime createdAt;
  final DateTime updatedAt;

  TokenLogModel({
    required this.id,
    this.owner,
    this.user,
    required this.endpoint,
    required this.model,
    required this.promptTokenCount,
    required this.candidatesTokenCount,
    required this.totalTokenCount,
    required this.thoughtsTokenCount,
    required this.serviceTier,
    required this.promptLength,
    required this.responseLength,
    this.error,
    this.errorCode,
    this.errorStatus,
    required this.success,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TokenLogModel.fromJson(Map<String, dynamic> json) {
    return TokenLogModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      owner: json['owner'] != null && json['owner'] is Map
          ? OwnerModel.fromJson(Map<String, dynamic>.from(json['owner'] as Map))
          : null,
      user: json['user'] != null && json['user'] is Map
          ? UserModel.fromJson(Map<String, dynamic>.from(json['user'] as Map))
          : null,

      endpoint: json['endpoint']?.toString() ?? '',
      model: json['model']?.toString() ?? 'gemini-2.5-flash',

      promptTokenCount: _toInt(json['promptTokenCount'] ?? json['inputTokens']),
      candidatesTokenCount: _toInt(json['candidatesTokenCount'] ?? json['outputTokens']),
      totalTokenCount: _toInt(json['totalTokenCount'] ?? json['totalTokens']),
      thoughtsTokenCount: _toInt(json['thoughtsTokenCount'] ?? json['thoughtsTokens']),

      serviceTier: json['serviceTier']?.toString() ?? 'standard',

      promptLength: _toInt(json['promptLength']),
      responseLength: _toInt(json['responseLength']),

      error: json['error']?.toString(),
      errorCode: json['errorCode'] != null ? _toInt(json['errorCode']) : null,
      errorStatus: json['errorStatus']?.toString(),

      success: json['success'] == true || json['success'] == 'true',

      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),

      updatedAt: json['updatedAt'] != null
          ? (DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}

class TokenTotalsModel {
  final int totalPromptTokens;
  final int totalCandidatesTokens;
  final int totalTokens;
  final int totalThoughtsTokens;

  final int requestCount;
  final int successCount;
  final int errorCount;

  TokenTotalsModel({
    required this.totalPromptTokens,
    required this.totalCandidatesTokens,
    required this.totalTokens,
    required this.totalThoughtsTokens,
    this.requestCount = 0,
    this.successCount = 0,
    this.errorCount = 0,
  });

  factory TokenTotalsModel.fromJson(Map<String, dynamic> json) {
    return TokenTotalsModel(
      totalPromptTokens: _toInt(json['totalPromptTokens'] ?? json['totalInputTokens'] ?? json['inputTokens']),
      totalCandidatesTokens: _toInt(json['totalCandidatesTokens'] ?? json['totalOutputTokens'] ?? json['outputTokens']),
      totalTokens: _toInt(json['totalTokens']),
      totalThoughtsTokens: _toInt(json['totalThoughtsTokens'] ?? json['thoughtsTokens'] ?? json['thoughts']),
      requestCount: _toInt(json['requestCount']),
      successCount: _toInt(json['successCount']),
      errorCount: _toInt(json['errorCount']),
    );
  }
}

class DailyTokenModel {
  final String date;
  final int totalTokens;
  final int inputTokens;
  final int outputTokens;

  DailyTokenModel({
    required this.date,
    required this.totalTokens,
    required this.inputTokens,
    required this.outputTokens,
  });

  factory DailyTokenModel.fromJson(Map<String, dynamic> json) {
    return DailyTokenModel(
      date: json['date']?.toString() ?? '',
      totalTokens: _toInt(json['totalTokens']),
      inputTokens: _toInt(json['inputTokens'] ?? json['totalPromptTokens']),
      outputTokens: _toInt(json['outputTokens'] ?? json['totalCandidatesTokens']),
    );
  }
}

class EndpointUsageModel {
  final String endpoint;
  final int totalTokens;
  final int requestCount;

  EndpointUsageModel({
    required this.endpoint,
    required this.totalTokens,
    required this.requestCount,
  });

  factory EndpointUsageModel.fromJson(Map<String, dynamic> json) {
    return EndpointUsageModel(
      endpoint: json['endpoint']?.toString() ?? '',
      totalTokens: _toInt(json['totalTokens']),
      requestCount: _toInt(json['requestCount'] ?? json['requests']),
    );
  }
}

class TokenUsageData {
  final TokenSummary summary;
  final List<TokenUsageOverTime> tokenUsageOverTime;
  final List<EndpointUsage> usageByEndpoint;
  final List<OwnerUsage> usageByOwner;
  final List<DetailedTokenLog> detailedLogs;
  final List<TokenLogModel> logs;

  TokenUsageData({
    required this.summary,
    required this.tokenUsageOverTime,
    required this.usageByEndpoint,
    required this.usageByOwner,
    required this.detailedLogs,
    this.logs = const [],
  });

  factory TokenUsageData.fromJson(Map<String, dynamic> json) {
    final summaryMap = json['summary'] is Map
        ? Map<String, dynamic>.from(json['summary'])
        : (json['totals'] is Map ? Map<String, dynamic>.from(json['totals']) : <String, dynamic>{});

    final overTimeList = (json['tokenUsageOverTime'] is List)
        ? (json['tokenUsageOverTime'] as List)
        : (json['dailyData'] is List ? json['dailyData'] as List : []);

    final endpointList = (json['usageByEndpoint'] is List)
        ? (json['usageByEndpoint'] as List)
        : (json['byEndpoint'] is List ? json['byEndpoint'] as List : []);

    final ownerList = (json['usageByOwner'] is List)
        ? (json['usageByOwner'] as List)
        : (json['byOwner'] is List ? json['byOwner'] as List : []);

    final rawLogsList = (json['logs'] is List)
        ? (json['logs'] as List)
        : ((json['detailedLogs'] is List) ? (json['detailedLogs'] as List) : []);

    final parsedTokenLogs = rawLogsList
        .map((e) => TokenLogModel.fromJson(e is Map ? Map<String, dynamic>.from(e) : {}))
        .toList();

    final parsedDetailedLogs = rawLogsList
        .map((e) => DetailedTokenLog.fromJson(e is Map ? Map<String, dynamic>.from(e) : {}))
        .toList();

    return TokenUsageData(
      summary: TokenSummary.fromJson(summaryMap),
      tokenUsageOverTime: overTimeList
          .map((e) => TokenUsageOverTime.fromJson(e is Map ? Map<String, dynamic>.from(e) : {}))
          .toList(),
      usageByEndpoint: endpointList
          .map((e) => EndpointUsage.fromJson(e is Map ? Map<String, dynamic>.from(e) : {}))
          .toList(),
      usageByOwner: ownerList
          .map((e) => OwnerUsage.fromJson(e is Map ? Map<String, dynamic>.from(e) : {}))
          .where((o) => o.requests > 0 || o.totalTokens > 0)
          .toList()
          ..sort((a, b) => b.totalTokens.compareTo(a.totalTokens)),
      detailedLogs: parsedDetailedLogs,
      logs: parsedTokenLogs,
    );
  }

  factory TokenUsageData.empty() {
    return TokenUsageData(
      summary: TokenSummary(
        totalInputTokens: 0,
        totalOutputTokens: 0,
        totalTokens: 0,
        thoughtsTokens: 0,
      ),
      tokenUsageOverTime: [],
      usageByEndpoint: [],
      usageByOwner: [],
      detailedLogs: [],
      logs: [],
    );
  }
}

class TokenSummary {
  final int totalInputTokens;
  final int totalOutputTokens;
  final int totalTokens;
  final int thoughtsTokens;

  TokenSummary({
    required this.totalInputTokens,
    required this.totalOutputTokens,
    required this.totalTokens,
    required this.thoughtsTokens,
  });

  factory TokenSummary.fromJson(Map<String, dynamic> json) {
    return TokenSummary(
      totalInputTokens: _toInt(json['totalPromptTokens'] ?? json['totalInputTokens'] ?? json['inputTokens']),
      totalOutputTokens: _toInt(json['totalCandidatesTokens'] ?? json['totalOutputTokens'] ?? json['outputTokens']),
      totalTokens: _toInt(json['totalTokens'] ?? json['totalTokenCount']),
      thoughtsTokens: _toInt(json['totalThoughtsTokens'] ?? json['thoughtsTokens'] ?? json['thoughts']),
    );
  }
}

class TokenUsageOverTime {
  final String date;
  final int inputTokens;
  final int outputTokens;
  final int totalTokens;

  TokenUsageOverTime({
    required this.date,
    required this.inputTokens,
    required this.outputTokens,
    required this.totalTokens,
  });

  factory TokenUsageOverTime.fromJson(Map<String, dynamic> json) {
    return TokenUsageOverTime(
      date: json['date']?.toString() ?? '',
      inputTokens: _toInt(json['inputTokens'] ?? json['totalPromptTokens']),
      outputTokens: _toInt(json['outputTokens'] ?? json['totalCandidatesTokens']),
      totalTokens: _toInt(json['totalTokens']),
    );
  }
}

class EndpointUsage {
  final String endpoint;
  final int requestCount;
  final int inputTokens;
  final int outputTokens;
  final int totalTokens;
  final int thoughtsTokens;

  int get requests => requestCount;

  EndpointUsage({
    required this.endpoint,
    required this.requestCount,
    required this.inputTokens,
    required this.outputTokens,
    required this.totalTokens,
    required this.thoughtsTokens,
  });

  factory EndpointUsage.fromJson(Map<String, dynamic> json) {
    return EndpointUsage(
      endpoint: json['endpoint']?.toString() ?? '-',
      requestCount: _toInt(json['requestCount'] ?? json['requests']),
      inputTokens: _toInt(json['totalPromptTokens'] ?? json['inputTokens']),
      outputTokens: _toInt(json['totalCandidatesTokens'] ?? json['outputTokens']),
      totalTokens: _toInt(json['totalTokens']),
      thoughtsTokens: _toInt(json['totalThoughtsTokens'] ?? json['thoughtsTokens']),
    );
  }
}

class OwnerUsage {
  final String ownerId;
  final String ownerName;
  final String email;
  final int requests;
  final int inputTokens;
  final int outputTokens;
  final int totalTokens;
  final int thoughtsTokens;

  String get id => ownerId;
  String get name => ownerName;
  int get requestCount => requests;

  OwnerUsage({
    required this.ownerId,
    required this.ownerName,
    required this.email,
    required this.requests,
    required this.inputTokens,
    required this.outputTokens,
    required this.totalTokens,
    required this.thoughtsTokens,
  });

  factory OwnerUsage.fromJson(Map<String, dynamic> json) {
    String name = '-';
    String mail = '-';
    String oId = json['ownerId']?.toString() ?? json['_id']?.toString() ?? '';

    if (json['owner'] is Map) {
      final oMap = json['owner'] as Map;
      name = oMap['name']?.toString() ?? '-';
      mail = oMap['email']?.toString() ?? '-';
      oId = oMap['_id']?.toString() ?? oMap['id']?.toString() ?? oId;
    } else {
      name = json['ownerName']?.toString() ?? json['name']?.toString() ?? '-';
      mail = json['email']?.toString() ?? '-';
    }

    return OwnerUsage(
      ownerId: oId,
      ownerName: name.isEmpty ? '-' : name,
      email: mail.isEmpty ? '-' : mail,
      requests: _toInt(json['requestCount'] ?? json['requests']),
      inputTokens: _toInt(json['totalPromptTokens'] ?? json['inputTokens']),
      outputTokens: _toInt(json['totalCandidatesTokens'] ?? json['outputTokens']),
      totalTokens: _toInt(json['totalTokens']),
      thoughtsTokens: _toInt(json['totalThoughtsTokens'] ?? json['thoughtsTokens']),
    );
  }
}

class DetailedTokenLog {
  final String id;
  final String date;
  final String ownerId;
  final String ownerName;
  final String userId;
  final String userName;
  final String userEmail;
  final String userRole;
  final String endpoint;
  final String model;
  final int inputTokens;
  final int outputTokens;
  final int totalTokens;
  final int thoughtsTokens;
  final String status;
  final String? error;

  DetailedTokenLog({
    required this.id,
    required this.date,
    required this.ownerId,
    required this.ownerName,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userRole,
    required this.endpoint,
    required this.model,
    required this.inputTokens,
    required this.outputTokens,
    required this.totalTokens,
    required this.thoughtsTokens,
    required this.status,
    this.error,
  });

  factory DetailedTokenLog.fromJson(Map<String, dynamic> json) {
    String name = 'Admin';
    String uName = '-';
    String uMail = '-';
    String uRole = 'owner';
    String uId = '';
    String oId = json['ownerId']?.toString() ?? '';

    if (json['owner'] is Map) {
      final oMap = json['owner'] as Map;
      name = oMap['name']?.toString() ?? 'Owner';
      oId = oMap['_id']?.toString() ?? oMap['id']?.toString() ?? oId;
    }

    if (json['user'] is Map) {
      final uMap = json['user'] as Map;
      uName = uMap['name']?.toString() ?? '-';
      uMail = uMap['email']?.toString() ?? '-';
      uRole = uMap['role']?.toString() ?? 'owner';
      uId = uMap['_id']?.toString() ?? uMap['id']?.toString() ?? '';
    } else {
      uName = name;
      uMail = json['email']?.toString() ?? '-';
      uId = json['userId']?.toString() ?? oId;
    }

    final isSuccess = json['success'] == true || json['success'] == 'true';
    final errMessage = json['error']?.toString();

    return DetailedTokenLog(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      date: json['date']?.toString() ?? json['createdAt']?.toString() ?? '',
      ownerId: oId,
      ownerName: name,
      userId: uId,
      userName: uName,
      userEmail: uMail,
      userRole: uRole,
      endpoint: json['endpoint']?.toString() ?? '',
      model: json['model']?.toString() ?? 'gemini-2.5-flash',
      inputTokens: _toInt(json['inputTokens'] ?? json['promptTokenCount'] ?? json['totalPromptTokens']),
      outputTokens: _toInt(json['outputTokens'] ?? json['candidatesTokenCount'] ?? json['totalCandidatesTokens']),
      totalTokens: _toInt(json['totalTokens'] ?? json['totalTokenCount']),
      thoughtsTokens: _toInt(json['thoughtsTokens'] ?? json['thoughtsTokenCount'] ?? json['totalThoughtsTokens']),
      status: isSuccess ? 'success' : 'error',
      error: errMessage,
    );
  }
}
