import 'package:flutter/material.dart';
import '../../../../shared/widgets/premium_card.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../patients/domain/repositories/patient_repository.dart';
import '../../../appointments/domain/repositories/appointment_repository.dart';
import '../../../billing/domain/repositories/invoice_repository.dart';
import '../../../appointments/domain/entities/appointment.dart';
import 'package:intl/intl.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _isLoading = true;
  int _totalPatients = 0;
  int _todayAppointmentsCount = 0;
  double _todayRevenue = 0.0;
  List<Appointment> _todayAppointments = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final patients = await sl<PatientRepository>().getPatients();
      final appointments = await sl<AppointmentRepository>().getAppointments();
      final invoices = await sl<InvoiceRepository>().getInvoices();

      // Filter today's appointments
      final now = DateTime.now();
      final todayApps = appointments.where((app) {
        return app.date.year == now.year &&
            app.date.month == now.month &&
            app.date.day == now.day;
      }).toList();

      double earned = 0.0;
      for (var inv in invoices) {
        earned += inv.paidAmount;
      }

      setState(() {
        _totalPatients = patients.length;
        _todayAppointmentsCount = todayApps.length;
        _todayAppointments = todayApps.isEmpty ? appointments.take(3).toList() : todayApps;
        _todayRevenue = earned;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final now = DateTime.now();
    final formattedDate = DateFormat('EEEE, d MMMM yyyy').format(now);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ClinicOS AI • لوحة التحكم'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: CircleAvatar(
              backgroundColor: Colors.indigo,
              child: Icon(Icons.person, color: Colors.white),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header Block
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مرحباً بك، د. خالد 👋',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedDate,
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.bolt, color: Colors.indigo, size: 18),
                      SizedBox(width: 4),
                      Text(
                        'Premium Mode',
                        style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 13),
                      )
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 24),

            // Performance Cards Grid
            _buildMetricsGrid(context),
            const SizedBox(height: 32),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quick Actions & Queue Timeline
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'المواعيد القادمة اليوم',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 16),
                      _buildUpcomingQueue(),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                // AI Assistant Widget & Quick Panel
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إجراءات سريعة / Shortcuts',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 16),
                      _buildQuickActions(context),
                      const SizedBox(height: 24),
                      _buildAIPanel(context),
                    ],
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final int crossAxisCount = screenWidth > 1100 ? 4 : (screenWidth > 600 ? 2 : 1);

    return GridView.count(
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: [
        _buildMetricCard(
          context,
          'إجمالي المرضى النشطين',
          '$_totalPatients',
          'مريض مسجل',
          Icons.people,
          Colors.indigo,
        ),
        _buildMetricCard(
          context,
          'مواعيد اليوم المجدولة',
          '$_todayAppointmentsCount',
          'موعد مؤكد',
          Icons.calendar_today,
          Colors.blue,
        ),
        _buildMetricCard(
          context,
          'الدخل الإجمالي المحصل',
          '${_todayRevenue.toStringAsFixed(0)} SAR',
          'تحصيل هذا الشهر',
          Icons.currency_exchange,
          const Color(0xFF10B981),
        ),
        _buildMetricCard(
          context,
          'حالة أتمتة الواتساب الذكية',
          'نشط / Active',
          'مذكّر المريض قبل ٢٤ ساعة',
          Icons.chat_bubble_outline,
          Colors.teal,
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    BuildContext context,
    String title,
    String value,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, color: Colors.grey)),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              )
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, letterSpacing: -0.5),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildUpcomingQueue() {
    if (_todayAppointments.isEmpty) {
      return PremiumCard(
        child: Container(
          padding: const EdgeInsets.all(24),
          alignment: Alignment.center,
          child: const Text('لا توجد مواعيد مضافة لليوم.', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return ListView.builder(
      itemCount: _todayAppointments.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final app = _todayAppointments[index];
        final timeFormatted = DateFormat('hh:mm a').format(app.date);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: PremiumCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    timeFormatted,
                    style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.patientName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'د. ${app.doctorName} • ${app.status}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      )
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return PremiumCard(
      child: Column(
        children: [
          _buildQuickActionRow(
            context,
            Icons.add_task,
            'جدولة موعد سريع',
            'إضافة موعد لجدول المواعيد اليوم',
            Colors.indigo,
          ),
          const Divider(height: 16),
          _buildQuickActionRow(
            context,
            Icons.person_add_outlined,
            'تسجيل مريض جديد',
            'فتح سجل دائم لمريض بالعيادة',
            Colors.blue,
          ),
          const Divider(height: 16),
          _buildQuickActionRow(
            context,
            Icons.add_card_outlined,
            'إنشاء فاتورة سريعة',
            'تحصيل مالي سريع من مريض',
            const Color(0xFF10B981),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionRow(
    BuildContext context,
    IconData icon,
    String title,
    String desc,
    Color color,
  ) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('الرجاء استخدام شريط التنقل الجانبي/السفلي للذهاب لصفحة $title'),
            duration: const Duration(seconds: 2),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(desc, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildAIPanel(BuildContext context) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.psychology, color: Colors.purple),
              SizedBox(width: 8),
              Text(
                'مساعد عيادة المطور ذكياً',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'أتمتة الواتساب أرسلت تذكيرات لجميع مواعيد الغد بنجاح. يمكنك استشارة الذكاء الاصطناعي في مركز الذكاء الاصطناعي لكتابة خطط علاجية وتلخيص التشخيصات الطبية بنقرة واحدة.',
            style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(Icons.insights, color: Colors.purple, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'توصية: تفقد المراجعات اليوم لتحسين الجدولة.',
                    style: TextStyle(color: Colors.purple, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
