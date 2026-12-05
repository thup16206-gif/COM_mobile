import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import 'commission_form_screen.dart';
import 'commission_list_screen.dart';
import 'dashboard_screen.dart';
import 'deadline_screen.dart';
import 'income_screen.dart';

/// Khung chính: thanh trên + 4 tab dưới.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  void _goTab(int i) => setState(() => _tab = i);

  void openCreate(BuildContext context) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CommissionFormScreen()),
      );

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onGoTab: _goTab, onCreate: () => openCreate(context)),
      CommissionListScreen(onCreate: () => openCreate(context)),
      const DeadlineScreen(),
      const IncomeScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 18,
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                  color: kPurple, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.palette_outlined,
                  color: Colors.white, size: 17),
            ),
            const SizedBox(width: 9),
            const Text('COM',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ],
        ),
        actions: const [
          CircleAvatar(
            radius: 15,
            backgroundColor: kPalePurple,
            child: Text('ME',
                style: TextStyle(
                    fontSize: 10, color: kPurple, fontWeight: FontWeight.w700)),
          ),
          SizedBox(width: 18),
        ],
      ),
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _goTab,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view, color: kPurple),
              label: 'Tổng quan'),
          NavigationDestination(
              icon: Icon(Icons.brush_outlined),
              selectedIcon: Icon(Icons.brush, color: kPurple),
              label: 'Commission'),
          NavigationDestination(
              icon: Icon(Icons.checklist_outlined),
              selectedIcon: Icon(Icons.checklist, color: kPurple),
              label: 'Deadline'),
          NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet, color: kPurple),
              label: 'Thu nhập'),
        ],
      ),
    );
  }
}
