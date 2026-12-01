import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heroicons/heroicons.dart';

import '../../core/theme/app_colors.dart';
import 'cash_closures_page.dart';
import 'dashboard_page.dart';
import 'inventory_page.dart';
import 'sales_history_page.dart';
import 'merchant_settings_page.dart';

class MerchantShellPage extends ConsumerStatefulWidget {
  const MerchantShellPage({super.key});

  @override
  ConsumerState<MerchantShellPage> createState() => _MerchantShellPageState();
}

class _MerchantShellPageState extends ConsumerState<MerchantShellPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const DashboardPage(),
      const InventoryPage(),
      const SalesHistoryPage(),
      const CashClosuresPage(),
      const MerchantSettingsPage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: HeroIcon(HeroIcons.chartBarSquare),
            selectedIcon:
                HeroIcon(HeroIcons.chartBarSquare, color: AppColors.neon),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: HeroIcon(HeroIcons.archiveBox),
            selectedIcon: HeroIcon(HeroIcons.archiveBox, color: AppColors.neon),
            label: 'Inventario',
          ),
          NavigationDestination(
            icon: HeroIcon(HeroIcons.banknotes),
            selectedIcon: HeroIcon(HeroIcons.banknotes, color: AppColors.neon),
            label: 'Ventas',
          ),
          NavigationDestination(
            icon: HeroIcon(HeroIcons.clipboardDocumentCheck),
            selectedIcon: HeroIcon(HeroIcons.clipboardDocumentCheck,
                color: AppColors.neon),
            label: 'Cierre',
          ),
          NavigationDestination(
            icon: HeroIcon(HeroIcons.cog6Tooth),
            selectedIcon: HeroIcon(HeroIcons.cog6Tooth, color: AppColors.neon),
            label: 'Negocio',
          ),
        ],
      ),
    );
  }
}
