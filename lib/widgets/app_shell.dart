import 'package:flutter/material.dart';
import '../screens/my_orders_page.dart';
import '../screens/my_home_page.dart';
import '../screens/perfil_page.dart';
import '../screens/seguimiento_page.dart';
import '../screens/store_page.dart';
import '../services/order_tracking_service.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';

class AppShell extends StatefulWidget {
  final String userName;
  const AppShell({super.key, required this.userName});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  final _session = SessionService();
  final _orders = OrderTrackingService();

  @override
  Widget build(BuildContext context) {
    final pages = [
      MyHomePage(
        userName: widget.userName,
        embedded: true,
        onOpenTracking: () => setState(() => _tab = 2),
        onOpenLatestOrder: _openLatestOrder,
      ),
      const StorePage(),
      const MyOrdersPage(),
      const PerfilPage(),
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          _tab == 0
              ? 'Inicio'
              : _tab == 1
              ? 'Tienda'
              : _tab == 2
              ? 'Mis pedidos'
              : 'Perfil',
        ),
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            label: 'Tienda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Pedidos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: _openLatestOrder,
              icon: const Icon(Icons.radar),
              label: const Text('Mi último pedido'),
            )
          : null,
    );
  }

  Future<void> _openLatestOrder() async {
    final orderId = await _session.getLastOrderId();
    if (orderId != null && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SeguimientoPage(orderId: orderId)),
      );
      return;
    }

    final latest = await _orders.findLatestOrderForCurrentUser();
    if (!mounted) return;
    if (latest == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se encontró un pedido reciente.')),
      );
      return;
    }

    await _session.setLastOrderId(latest.id);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SeguimientoPage(orderId: latest.id)),
    );
  }
}
