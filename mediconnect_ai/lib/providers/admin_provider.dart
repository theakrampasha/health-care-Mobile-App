import 'package:material_ui/material_ui.dart';
import '../config/theme.dart';
import '../models/doctor_model.dart';
import '../models/hospital_model.dart';
import '../services/admin_api_service.dart';
import 'hospital_provider.dart';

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
  HospitalProvider? _hospitalProvider;

  AdminProvider({this._api});

  void attachHospitalProvider(HospitalProvider hospitalProvider) {
    _hospitalProvider = hospitalProvider;
  }

  bool _isLoading = false;
  bool _isLiveConnected = false;
  String? _statusMessage;

  int _totalRules = 6;
  int _totalExecutions = 14;
  int _totalAppointments = 28;
  int _activeAgents = 15;
  String _subscriptionPlan = 'ENTERPRISE_AI (Demo)';
  String _subscriptionStatus = 'ACTIVE';
  int _aiQuota = 50000;

  // Customizable Portal preferences
  Color _portalAccentColor = AppTheme.primary;
  bool _showAnalyticsCard = true;
  bool _showSubscriptionCard = true;
  bool _showKnowledgeModule = true;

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

  String get customHospitalTitle =>
      _hospitalProvider?.selectedHospital.name ?? 'MediConnect Super Specialty';
  Color get portalAccentColor => _portalAccentColor;
  bool get showAnalyticsCard => _showAnalyticsCard;
  bool get showSubscriptionCard => _showSubscriptionCard;
  bool get showKnowledgeModule => _showKnowledgeModule;

  List<DoctorModel> get doctors => _hospitalProvider?.allDoctors ?? const [];
  List<DepartmentModel> get departments =>
      _hospitalProvider?.departments ?? const [];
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

      await _hospitalProvider?.loadFromBackend();
      _isLiveConnected = true;
    } catch (_) {
      _isLiveConnected = false;
      _statusMessage =
          'Backend admin APIs unavailable; showing Shared Local Demo Mode.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleAutomationRule(int ruleId, bool enabled) async {
    final idx = _automationRules.indexWhere((r) => r.id == ruleId);
    if (idx == -1) return false;

    final rule = _automationRules[idx];
    if (_isLiveConnected && rule.isLivePersisted && _api != null) {
      try {
        await _api.toggleAutomationRule(ruleId, enabled);
        rule.enabled = enabled;
        _statusMessage = 'Saved rule "${rule.name}" to server.';
        notifyListeners();
        return true;
      } catch (_) {
        // Preserve previous confirmed state on failure
        _statusMessage =
            'Synchronization Failed: could not update "${rule.name}".';
        notifyListeners();
        return false;
      }
    }

    rule.enabled = enabled;
    _statusMessage = 'Demo Mode: "${rule.name}" updated locally.';
    notifyListeners();
    return true;
  }

  void toggleLocalAgent(String name, bool enabled) {
    _localAgentToggles[name] = enabled;
    notifyListeners();
  }

  Future<void> updatePortalCustomization({
    String? title,
    Color? accentColor,
    bool? showAnalytics,
    bool? showSubscription,
    bool? showKnowledge,
  }) async {
    if (title != null && title.trim().isNotEmpty && _hospitalProvider != null) {
      final current = _hospitalProvider!.selectedHospital;
      await _hospitalProvider!
          .updateHospitalInfo(current.copyWith(name: title.trim()));
    }
    if (accentColor != null) _portalAccentColor = accentColor;
    if (showAnalytics != null) _showAnalyticsCard = showAnalytics;
    if (showSubscription != null) _showSubscriptionCard = showSubscription;
    if (showKnowledge != null) _showKnowledgeModule = showKnowledge;
    notifyListeners();
  }

  Future<void> updateHospitalDetails(HospitalModel updated) async {
    await _hospitalProvider?.updateHospitalInfo(updated);
    notifyListeners();
  }

  Future<void> addLocalDemoDepartment(String name) async {
    await _hospitalProvider?.addDepartment(name);
    notifyListeners();
  }

  Future<void> toggleDepartmentActive(String deptId, bool active) async {
    await _hospitalProvider?.toggleDepartmentActive(deptId, active);
    notifyListeners();
  }

  Future<void> addLocalDemoDoctor({
    required String name,
    required String department,
    required String qualification,
    required double fee,
    int durationMinutes = 15,
    String workingHours = '09:00 AM - 06:00 PM',
    List<String> slots = const ['10:00 AM', '11:00 AM', '04:00 PM'],
  }) async {
    final doc = DoctorModel(
      id: 'doc-${DateTime.now().millisecondsSinceEpoch}',
      hospitalId: _hospitalProvider?.selectedHospital.id ?? 'hosp-1',
      name: name.trim().startsWith('Dr.') ? name.trim() : 'Dr. ${name.trim()}',
      department: department,
      qualification: qualification.trim().isEmpty ? 'MBBS, MD' : qualification,
      experienceYears: 5,
      consultationFee: fee,
      consultationDurationMinutes: durationMinutes,
      rating: 4.8,
      reviewCount: 0,
      isAvailableToday: true,
      isActive: true,
      nextAvailableLabel: 'Today, ${slots.isNotEmpty ? slots.first : "10:00 AM"}',
      workingHoursLabel: workingHours,
      languages: const ['English'],
      bio: 'Added via Hospital Admin Portal (Local Demo).',
      availableSlots: slots,
    );
    await _hospitalProvider?.addDoctor(doc);
    notifyListeners();
  }

  Future<void> updateDoctor(DoctorModel updated) async {
    await _hospitalProvider?.updateDoctor(updated);
    notifyListeners();
  }

  Future<void> toggleDoctorActive(String doctorId, bool active) async {
    await _hospitalProvider?.toggleDoctorActive(doctorId, active);
    notifyListeners();
  }

  Future<void> resetLocalDemoData() async {
    await _hospitalProvider?.resetDemoData();
    _automationRules = _defaultDemoRules();
    _portalAccentColor = AppTheme.primary;
    _showAnalyticsCard = true;
    _showSubscriptionCard = true;
    _showKnowledgeModule = true;
    _statusMessage = 'Demo data reset to defaults.';
    notifyListeners();
  }
}
