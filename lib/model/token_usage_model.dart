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
          : (json['summary'] != null || json['totals'] != null || json['tokenUsageOverTime'] != null || json['dailyData'] != null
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

class TokenUsageData {
  final TokenSummary summary;
  final List<TokenUsageOverTime> tokenUsageOverTime;
  final List<EndpointUsage> usageByEndpoint;
  final List<OwnerUsage> usageByOwner;
  final List<DetailedTokenLog> detailedLogs;

  TokenUsageData({
    required this.summary,
    required this.tokenUsageOverTime,
    required this.usageByEndpoint,
    required this.usageByOwner,
    required this.detailedLogs,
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

    final ownerList = (json['usageByOwner'] is List) ? (json['usageByOwner'] as List) : [];
    final logsList = (json['detailedLogs'] is List) ? (json['detailedLogs'] as List) : [];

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
          .toList(),
      detailedLogs: logsList
          .map((e) => DetailedTokenLog.fromJson(e is Map ? Map<String, dynamic>.from(e) : {}))
          .toList(),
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
      totalInputTokens: _toInt(json['totalInputTokens'] ?? json['totalPromptTokens'] ?? json['inputTokens']),
      totalOutputTokens: _toInt(json['totalOutputTokens'] ?? json['totalCandidatesTokens'] ?? json['outputTokens']),
      totalTokens: _toInt(json['totalTokens']),
      thoughtsTokens: _toInt(json['thoughtsTokens'] ?? json['totalThoughtsTokens'] ?? json['thoughts']),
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
  final int requests;
  final int inputTokens;
  final int outputTokens;
  final int totalTokens;

  EndpointUsage({
    required this.endpoint,
    required this.requests,
    required this.inputTokens,
    required this.outputTokens,
    required this.totalTokens,
  });

  factory EndpointUsage.fromJson(Map<String, dynamic> json) {
    return EndpointUsage(
      endpoint: json['endpoint']?.toString() ?? '',
      requests: _toInt(json['requests'] ?? json['requestCount']),
      inputTokens: _toInt(json['inputTokens'] ?? json['totalPromptTokens']),
      outputTokens: _toInt(json['outputTokens'] ?? json['totalCandidatesTokens']),
      totalTokens: _toInt(json['totalTokens']),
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

  OwnerUsage({
    required this.ownerId,
    required this.ownerName,
    required this.email,
    required this.requests,
    required this.inputTokens,
    required this.outputTokens,
    required this.totalTokens,
  });

  factory OwnerUsage.fromJson(Map<String, dynamic> json) {
    return OwnerUsage(
      ownerId: json['ownerId']?.toString() ?? json['_id']?.toString() ?? '',
      ownerName: json['ownerName']?.toString() ?? json['name']?.toString() ?? 'Owner',
      email: json['email']?.toString() ?? '',
      requests: _toInt(json['requests'] ?? json['requestCount']),
      inputTokens: _toInt(json['inputTokens'] ?? json['totalPromptTokens']),
      outputTokens: _toInt(json['outputTokens'] ?? json['totalCandidatesTokens']),
      totalTokens: _toInt(json['totalTokens']),
    );
  }
}

class DetailedTokenLog {
  final String id;
  final String date;
  final String ownerId;
  final String ownerName;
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
    return DetailedTokenLog(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      date: json['date']?.toString() ?? json['createdAt']?.toString() ?? '',
      ownerId: json['ownerId']?.toString() ?? '',
      ownerName: json['ownerName']?.toString() ?? json['user']?.toString() ?? 'Admin',
      endpoint: json['endpoint']?.toString() ?? '',
      model: json['model']?.toString() ?? 'gemini-2.5-flash',
      inputTokens: _toInt(json['inputTokens'] ?? json['totalPromptTokens']),
      outputTokens: _toInt(json['outputTokens'] ?? json['totalCandidatesTokens']),
      totalTokens: _toInt(json['totalTokens']),
      thoughtsTokens: _toInt(json['thoughtsTokens'] ?? json['totalThoughtsTokens']),
      status: json['status']?.toString() ?? 'success',
      error: json['error']?.toString(),
    );
  }
}
