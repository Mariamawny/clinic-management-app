import 'package:flutter/material.dart';
import '../../../../shared/widgets/premium_card.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/services/ai_service.dart';
import '../../../patients/domain/repositories/patient_repository.dart';
import '../../../appointments/domain/repositories/appointment_repository.dart';
import '../../../billing/domain/repositories/invoice_repository.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({Key? key}) : super(key: key);

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  final AIService _aiService = sl<AIService>();

  bool _isLoadingMetrics = true;
  bool _isLoadingAI = false;

  int _totalPatients = 0;
  int _totalAppointments = 0;
  double _totalRevenue = 0.0;
  double _pendingRevenue = 0.0;
  double _completionRate = 0.0;

  Map<String, dynamic>? _aiAnalysisResult;

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    setState(() {
      _isLoadingMetrics = true;
    });

    try {
      final patients = await sl<PatientRepository>().getPatients();
      final appointments = await sl<AppointmentRepository>().getAppointments();
      final invoices = await sl<InvoiceRepository>().getInvoices();

      int completed = appointments.where((a) => a.status.toLowerCase() == 'completed').length;

      double earned = 0.0;
      double pending = 0.0;
      for (var inv in invoices) {
        earned += inv.paidAmount;
        pending += inv.dueAmount;
      }

      setState(() {
        _totalPatients = patients.length;
        _totalAppointments = appointments.length;
        _totalRevenue = earned;
        _pendingRevenue = pending;
        _completionRate = appointments.isEmpty ? 0.0 : (completed / appointments.length) * 100;
        _isLoadingMetrics = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMetrics = false;
      });
    }
  }

  Future<void> _runAIAnalysis() async {
    setState(() {
      _isLoadingAI = true;
    });

    try {
      final result = await _aiService.generateAnalyticsReport(
        totalPatients: _totalPatients,
        totalAppointments: _totalAppointments,
        totalRevenue: _totalRevenue,
        pendingRevenue: _pendingRevenue,
      );

      setState(() {
        _aiAnalysisResult = result;
        _isLoadingAI = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingAI = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير والتحليلات الذكية • Reports & Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _loadMetrics();
              setState(() {
                _aiAnalysisResult = null;
              });
            },
          ),
        ],
      ),
      body: _isLoadingMetrics
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مؤشرات الأداء الرئيسية (KPIs)',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildStatsGrid(),
                  const SizedBox(height: 24),
                  _buildAIEngineSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildStatCard('إجمالي المرضى', '$_totalPatients', Icons.people_outline, Colors.blue),
        _buildStatCard('إجمالي المواعيد', '$_totalAppointments', Icons.calendar_today_outlined, Colors.indigo),
        _buildStatCard('نسبة اكتمال المواعيد', '${_completionRate.toStringAsFixed(1)}%', Icons.task_alt, const Color(0xFF10B981)),
        _buildStatCard('معدل التحصيل المالي', '${((_totalRevenue / (_totalRevenue + _pendingRevenue == 0 ? 1 : _totalRevenue + _pendingRevenue)) * 100).toStringAsFixed(1)}%', Icons.monetization_on_outlined, Colors.orange),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildAIEngineSection() {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology, color: Colors.purple, size: 28),
              const SizedBox(width: 8),
              Text(
                'التحليلات والتوصيات بالذكاء الاصطناعي • ClinicOS AI Advisor',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 24),
          const Text(
            'يقوم نظام الذكاء الاصطناعي بمراجعة جميع مؤشرات العيادة (التشغيلية والمالية)، ويمنحك تقريراً تنفذياً ذكياً لتسريع نمو العيادة وزيادة نسبة التحصيل وتقليل غياب المرضى.',
            style: TextStyle(color: Colors.grey, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 16),
          if (_aiAnalysisResult == null)
            Center(
              child: ElevatedButton.icon(
                onPressed: _isLoadingAI ? null : _runAIAnalysis,
                icon: _isLoadingAI
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.bolt, color: Colors.white),
                label: const Text('توليد التقرير الذكي الآن / Generate AI Analysis'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.purple.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ملخص تنفيذي / Executive Summary:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.purple),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _aiAnalysisResult!['executiveSummary'] ?? '',
                        style: const TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '💡 توصيات تشغيلية لتطوير كفاءة العمل:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.indigo),
                ),
                const SizedBox(height: 8),
                ...List<String>.from(_aiAnalysisResult!['operationalInsights'] ?? [])
                    .map((ins) => _buildBulletPoint(ins)),
                const SizedBox(height: 20),
                const Text(
                  '💵 توصيات مالية لزيادة نسبة التحصيل والأرباح:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF10B981)),
                ),
                const SizedBox(height: 8),
                ...List<String>.from(_aiAnalysisResult!['financialRecommendations'] ?? [])
                    .map((rec) => _buildBulletPoint(rec)),
                const SizedBox(height: 24),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: _runAIAnalysis,
                    icon: const Icon(Icons.refresh, color: Colors.purple),
                    label: const Text('إعادة تحليل البيانات / Re-analyze', style: TextStyle(color: Colors.purple)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.purple),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.arrow_right_alt, color: Colors.indigo, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          )
        ],
      ),
    );
  }
}
