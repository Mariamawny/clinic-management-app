import 'package:flutter/material.dart';

// Import All 6 Pages
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/appointments/presentation/pages/appointments_page.dart';
import '../../features/patients/presentation/pages/patients_page.dart';
import '../../features/billing/presentation/pages/billing_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';
import '../../features/ai_center/presentation/pages/ai_center_page.dart';

class MainNavigationLayout extends StatefulWidget {
  const MainNavigationLayout({Key? key}) : super(key: key);

  @override
  State<MainNavigationLayout> createState() => _MainNavigationLayoutState();
}

class _MainNavigationLayoutState extends State<MainNavigationLayout> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardPage(),
    const AppointmentsPage(),
    const PatientsPage(),
    const BillingPage(),
    const ReportsPage(),
    const AICenterPage(),
  ];

  final List<Map<String, dynamic>> _navItems = [
    {'title': 'لوحة التحكم', 'label': 'Dashboard', 'icon': Icons.dashboard_outlined, 'activeIcon': Icons.dashboard},
    {'title': 'المواعيد', 'label': 'Appointments', 'icon': Icons.calendar_month_outlined, 'activeIcon': Icons.calendar_month},
    {'title': 'المرضى', 'label': 'Patients', 'icon': Icons.people_alt_outlined, 'activeIcon': Icons.people_alt},
    {'title': 'الفواتير', 'label': 'Billing', 'icon': Icons.receipt_long_outlined, 'activeIcon': Icons.receipt_long},
    {'title': 'التقارير', 'label': 'Reports', 'icon': Icons.analytics_outlined, 'activeIcon': Icons.analytics},
    {'title': 'الذكاء الاصطناعي', 'label': 'AI Center', 'icon': Icons.psychology_outlined, 'activeIcon': Icons.psychology},
  ];

  @override
  Widget build(BuildContext context) {
    final bool isWideScreen = MediaQuery.of(context).size.width > 900;

    if (isWideScreen) {
      return Scaffold(
        body: Row(
          children: [
            // Premium Linear-style Sidebar
            Container(
              width: 260,
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                border: Border(
                  right: BorderSide(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.grey.withOpacity(0.15)
                        : Colors.white.withOpacity(0.05),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  // App Brand Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.indigo.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.healing, color: Colors.indigo, size: 28),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ClinicOS AI',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 0.5),
                            ),
                            Text(
                              'Premium Platform',
                              style: TextStyle(color: Colors.grey, fontSize: 11),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                  const Divider(height: 32, indent: 20, endIndent: 20),
                  // Sidebar Items
                  Expanded(
                    child: ListView.builder(
                      itemCount: _navItems.length,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemBuilder: (context, index) {
                        final item = _navItems[index];
                        final isSelected = _currentIndex == index;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _currentIndex = index;
                              });
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.indigo.withOpacity(0.08) : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isSelected ? item['activeIcon'] : item['icon'],
                                    color: isSelected ? Colors.indigo : Colors.grey[600],
                                    size: 22,
                                  ),
                                  const SizedBox(width: 16),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['title'],
                                        style: TextStyle(
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                          color: isSelected ? Colors.indigo : Colors.grey[800],
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        item['label'],
                                        style: TextStyle(
                                          color: isSelected ? Colors.indigo.withOpacity(0.7) : Colors.grey[500],
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 20, endIndent: 20),
                  // Sidebar Footer
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.indigo,
                          child: Icon(Icons.person, color: Colors.white, size: 18),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('د. خالد عبد العزيز', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            Text('طبيب عيون', style: TextStyle(color: Colors.grey, fontSize: 11)),
                          ],
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.logout, size: 18, color: Colors.grey),
                          onPressed: () {},
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
            // Subpage Body
            Expanded(
              child: _pages[_currentIndex],
            ),
          ],
        ),
      );
    } else {
      // Mobile / Compact Layout
      return Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: _navItems.map((item) {
            return NavigationDestination(
              icon: Icon(item['icon']),
              selectedIcon: Icon(item['activeIcon'], color: Colors.indigo),
              label: item['label'],
            );
          }).toList(),
        ),
      );
    }
  }
}
