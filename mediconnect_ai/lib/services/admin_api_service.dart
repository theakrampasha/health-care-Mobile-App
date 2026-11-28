import 'api_client.dart';

/// Reuses existing read and automation-toggle endpoints from Spring Boot.
class AdminApiService {
  final ApiClient _client;

  AdminApiService(this._client);

  Future<Map<String, dynamic>> fetchCommandCenterSummary() async {
    final res =
        await _client.dio.get<Map<String, dynamic>>('/analytics/command-center');
    return res.data ?? {};
  }

  Future<List<Map<String, dynamic>>> fetchAutomationRules() async {
    final res = await _client.dio.get<List<dynamic>>('/automations');
    return (res.data ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> toggleAutomationRule(
      int ruleId, bool enabled) async {
    final res = await _client.dio.patch<Map<String, dynamic>>(
      '/automations/$ruleId/toggle',
      queryParameters: {'enabled': enabled},
    );
    return res.data ?? {};
  }

  Future<List<Map<String, dynamic>>> fetchAutomationExecutions() async {
    final res =
        await _client.dio.get<List<dynamic>>('/automations/executions');
    return (res.data ?? []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> fetchKnowledgeDocuments() async {
    final res =
        await _client.dio.get<List<dynamic>>('/knowledge-documents');
    return (res.data ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>?> fetchMySubscription() async {
    final res =
        await _client.dio.get<Map<String, dynamic>>('/subscriptions/my');
    return res.data;
  }
}
