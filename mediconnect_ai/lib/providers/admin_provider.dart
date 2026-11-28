import 'package:material_ui/material_ui.dart';
import '../config/theme.dart';
import '../core/constants/demo_data.dart';
import '../models/doctor_model.dart';
import '../models/hospital_model.dart';
import '../services/admin_api_service.dart';

class AdminAutomationRuleItem {
  final int id;
  final String name;
  final String triggerEvent;
  final String responsibleAgent;
  final bool requiresApproval;
  final bool isLivePersisted;
  bool enabled;

  AdminAutomationRuleItem({
    required this.id,
    required this.name,
    required this.triggerEvent,
    required this.responsibleAgent,
    required this.requiresApproval,
    required this.isLivePersisted,
    required this.enabled,
  });
}

class AdminProvider extends ChangeNotifier {
  final AdminApiService? _api;

  AdminProvider({this._api});

  bool _isLoading = false;
  bool _isLiveConnected = false;
  String? _statusMessage;

  // Live or fallback metrics
  int _totalRules = 6;
  int _totalExecutions = 14;
  int _totalAppointments = 28;
  int _activeAgents = 15;
  String _subscriptionPlan = 'ENTERPRISE_AI (Demo)';
  String _subscriptionStatus = 'ACTIVE';
  int _aiQuota = 50000;

  // Customizable Hospital Portal preferences (Local UI state)
  String _customHospitalTitle = 'MediConnect Super Specialty';
  Color _portalAccentColor = AppTheme.primary;
  bool _showAnalyticsCard = true;
  bool _showSubscriptionCard = true;
  bool _showKnowledgeModule = true;

  // Local Demo + Live-synced collections
  List<DoctorModel> _localDoctors = List.of(DemoData.doctors);
  List<DepartmentModel> _localDepartments = List.of(DemoData.departments);
  List<Map<String, dynamic>> _knowledgeDocs = [
    {
      'title': 'OPD Timings & Emergency Policy',
      'category': 'TIMINGS',
      'content':
          'OPD hours are 8:00 AM to 8:00 PM Mon-Sat. Emergency operates 24x7.',
    },
  ];
  List<Map<String, dynamic>> _executions = [];

  List<AdminAutomationRuleItem> _automationRules = _defaultDemoRules();

  final Map<String, bool> _localAgentToggles = {
    'Supervisor Agent': true,
    'Doctor Availability Agent': true,
    'Appointment Agent': true,
    'WhatsApp Agent': true,
    'Voice Agent': true,
    'Waiting List Agent': true,
    'Notification Agent': true,
    'Human Escalation Agent': true,
  };

  bool get isLoading => _isLoading;
  bool get isLiveConnected => _isLiveConnected;
  String? get statusMessage => _statusMessage;
  int get totalRules => _totalRules;
  int get totalExecutions => _totalExecutions;
  int get totalAppointments => _totalAppointments;
  int get activeAgents => _activeAgents;
  String get subscriptionPlan => _subscriptionPlan;
  String get subscriptionStatus => _subscriptionStatus;
  int get aiQuota => _aiQuota;

  String get customHospitalTitle => _customHospitalTitle;
  Color get portalAccentColor => _portalAccentColor;
  bool get showAnalyticsCard => _showAnalyticsCard;
  bool get showSubscriptionCard => _showSubscriptionCard;
  bool get showKnowledgeModule => _showKnowledgeModule;

  List<DoctorModel> get doctors => List.unmodifiable(_localDoctors);
  List<DepartmentModel> get departments => List.unmodifiable(_localDepartments);
  List<Map<String, dynamic>> get knowledgeDocs =>
      List.unmodifiable(_knowledgeDocs);
  List<Map<String, dynamic>> get executions => List.unmodifiable(_executions);
  List<AdminAutomationRuleItem> get automationRules =>
      List.unmodifiable(_automationRules);
  Map<String, bool> get localAgentToggles =>
      Map.unmodifiable(_localAgentToggles);

  static List<AdminAutomationRuleItem> _defaultDemoRules() => [
        AdminAutomationRuleItem(
          id: 1,
          name: 'Appointment Confirmation Alert',
          triggerEvent: 'APPOINTMENT_CREATED',
          responsibleAgent: 'NotificationAgent',
          requiresApproval: false,
          isLivePersisted: false,
          enabled: true,
        ),
        AdminAutomationRuleItem(
          id: 2,
          name: 'Waiting List Slot Backfill',
          triggerEvent: 'APPOINTMENT_SLOT_RELEASED',
          responsibleAgent: 'WaitingListAgent',
          requiresApproval: false,
          isLivePersisted: false,
          enabled: true,
        ),
        AdminAutomationRuleItem(
          id: 3,
          name: '24h Appointment Reminder',
          triggerEvent: 'APPOINTMENT_REMINDER_DUE',
          responsibleAgent: 'NotificationAgent',
          requiresApproval: false,
          isLivePersisted: false,
          enabled: true,
        ),
        AdminAutomationRuleItem(
          id: 4,
          name: 'Doctor Leave Rescheduling',
          triggerEvent: 'DOCTOR_LEAVE_CREATED',
          responsibleAgent: 'AppointmentAgent',
          requiresApproval: true,
          isLivePersisted: false,
          enabled: true,
        ),
      ];

  Future<void> loadDashboard({required bool isLiveAuthenticated}) async {
    if (_api == null || !isLiveAuthenticated) {
      _isLiveConnected = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _statusMessage = null;
    notifyListeners();

    try {
      final summary = await _api.fetchCommandCenterSummary();
      _totalRules = (summary['totalAutomationRules'] as num?)?.toInt() ?? 0;
      _totalExecutions =
          (summary['totalAutomationExecutions'] as num?)?.toInt() ?? 0;
      _totalAppointments =
          (summary['totalAppointments'] as num?)?.toInt() ?? 0;
      _activeAgents = (summary['activeAgents'] as num?)?.toInt() ?? 15;

      final rulesRaw = await _api.fetchAutomationRules();
      if (rulesRaw.isNotEmpty) {
        _automationRules = rulesRaw
            .map((r) => AdminAutomationRuleItem(
                  id: (r['id'] as num).toInt(),
                  name: r['name'] as String? ?? 'Rule',
                  triggerEvent: r['triggerEvent'] as String? ?? '',
                  responsibleAgent: r['responsibleAgent'] as String? ?? '',
                  requiresApproval:
                      r['requiresHumanApproval'] as bool? ?? false,
                  isLivePersisted: true,
                  enabled: r['enabled'] as bool? ?? true,
                ))
            .toList();
      }

      _executions = await _api.fetchAutomationExecutions();
      final docs = await _api.fetchKnowledgeDocuments();
      if (docs.isNotEmpty) _knowledgeDocs = docs;

      final sub = await _api.fetchMySubscription();
      if (sub != null) {
        _subscriptionPlan = sub['planName'] as String? ?? _subscriptionPlan;
        _subscriptionStatus = sub['status'] as String? ?? _subscriptionStatus;
        _aiQuota = (sub['aiMonthlyQuota'] as num?)?.toInt() ?? _aiQuota;
      }

      _isLiveConnected = true;
    } catch (_) {
      _isLiveConnected = false;
      _statusMessage =
          'Backend admin APIs unavailable; showing Local Demo Mode.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleAutomationRule(int ruleId, bool enabled) async {
    final idx = _automationRules.indexWhere((r) => r.id == ruleId);
    if (idx == -1) return;

    final rule = _automationRules[idx];
    if (_isLiveConnected && rule.isLivePersisted && _api != null) {
      try {
        await _api.toggleAutomationRule(ruleId, enabled);
        rule.enabled = enabled;
        _statusMessage = 'Saved rule "${rule.name}" to server.';
        notifyListeners();
        return;
      } catch (_) {
        _statusMessage = 'Failed to update rule on server.';
        notifyListeners();
        return;
      }
    }

    rule.enabled = enabled;
    _statusMessage = 'Local Demo: "${rule.name}" updated locally only.';
    notifyListeners();
  }

  void toggleLocalAgent(String name, bool enabled) {
    _localAgentToggles[name] = enabled;
    notifyListeners();
  }

  // Customizable Portal Controls (Local UI state)
  void updatePortalCustomization({
    String? title,
    Color? accentColor,
    bool? showAnalytics,
    bool? showSubscription,
    bool? showKnowledge,
  }) {
    if (title != null && title.trim().isNotEmpty) {
      _customHospitalTitle = title.trim();
    }
    if (accentColor != null) _portalAccentColor = accentColor;
    if (showAnalytics != null) _showAnalyticsCard = showAnalytics;
    if (showSubscription != null) _showSubscriptionCard = showSubscription;
    if (showKnowledge != null) _showKnowledgeModule = showKnowledge;
    notifyListeners();
  }

  // Local Demo CRUD (Explicitly does NOT pretend to persist to MySQL)
  void addLocalDemoDepartment(String name) {
    if (name.trim().isEmpty) return;
    _localDepartments.add(DepartmentModel(
      id: 'local-dept-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      iconName: 'medical',
      doctorCount: 0,
    ));
    notifyListeners();
  }

  void addLocalDemoDoctor({
    required String name,
    required String department,
    required String qualification,
    required double fee,
  }) {
    _localDoctors.insert(
      0,
      DoctorModel(
        id: 'local-doc-${DateTime.now().millisecondsSinceEpoch}',
        hospitalId: 'hosp-1',
        name: name.trim().startsWith('Dr.') ? name.trim() : 'Dr. ${name.trim()}',
        department: department,
        qualification: qualification.trim().isEmpty ? 'MBBS, MD' : qualification,
        experienceYears: 5,
        consultationFee: fee,
        rating: 4.8,
        reviewCount: 0,
        isAvailableToday: true,
        nextAvailableLabel: 'Local Demo',
        languages: const ['English'],
        bio: 'Added in Local Demo Mode (not persisted to server).',
        availableSlots: const ['10:00 AM', '11:00 AM'],
      ),
    );
    notifyListeners();
  }

  void resetLocalDemoData() {
    _localDoctors = List.of(DemoData.doctors);
    _localDepartments = List.of(DemoData.departments);
    _automationRules = _defaultDemoRules();
    _customHospitalTitle = 'MediConnect Super Specialty';
    _portalAccentColor = AppTheme.primary;
    _showAnalyticsCard = true;
    _showSubscriptionCard = true;
    _showKnowledgeModule = true;
    _statusMessage = 'Local demo data reset.';
    notifyListeners();
  }
}
