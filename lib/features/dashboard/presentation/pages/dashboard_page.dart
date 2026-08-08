import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ClinicOS AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: CircleAvatar(
              child: Icon(Icons.person),
            ),
          )
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 1200) {
            return _buildLargeScreen();
          } else if (constraints.maxWidth > 800) {
            return _buildMediumScreen();
          } else {
            return _buildSmallScreen();
          }
        },
      ),
    );
  }

  Widget _buildLargeScreen() {
    return const Center(child: Text('Large Screen Dashboard (Tablet/Desktop)'));
  }

  Widget _buildMediumScreen() {
    return const Center(child: Text('Medium Screen Dashboard (Small Tablet)'));
  }

  Widget _buildSmallScreen() {
    return const Center(child: Text('Small Screen Dashboard (Phone)'));
  }
}
