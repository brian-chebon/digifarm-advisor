import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/prices_provider.dart';
import '../../providers/weather_provider.dart';
import '../../widgets/offline_banner.dart';
import 'weather_card.dart';
import 'price_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final user = context.read<AuthProvider>().user;
    final county = user?.county ?? 'Nakuru';
    context.read<WeatherProvider>().fetchWeather(county);
    context.read<PricesProvider>().fetchPrices(county: county);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DigiFarm Advisor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.inbox),
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => _loadData(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Greeting
                  Consumer<AuthProvider>(
                    builder: (context, auth, _) {
                      final name = auth.user?.name ?? 'Farmer';
                      return Text(
                        'Habari, $name!',
                        style: Theme.of(context).textTheme.headlineMedium,
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  // Weather card
                  const WeatherCard(),
                  const SizedBox(height: 16),
                  // Price card
                  const PriceCard(),
                  const SizedBox(height: 24),
                  // Quick actions
                  Text(
                    'Quick Actions',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.3,
                    children: [
                      _ActionTile(
                        icon: Icons.add_circle_outline,
                        label: 'New Listing',
                        color: AppTheme.primaryGreen,
                        onTap: () => Navigator.pushNamed(context, AppRoutes.newListing),
                      ),
                      _ActionTile(
                        icon: Icons.store,
                        label: 'Marketplace',
                        color: AppTheme.harvestGold,
                        onTap: () => Navigator.pushNamed(context, AppRoutes.listings),
                      ),
                      _ActionTile(
                        icon: Icons.list_alt,
                        label: 'My Listings',
                        color: AppTheme.earthBrown,
                        onTap: () => Navigator.pushNamed(context, AppRoutes.myListings),
                      ),
                      _ActionTile(
                        icon: Icons.chat_bubble_outline,
                        label: 'Inbox',
                        color: AppTheme.skyBlue,
                        onTap: () => Navigator.pushNamed(context, AppRoutes.inbox),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryGreen,
        onTap: (index) {
          setState(() => _currentIndex = index);
          switch (index) {
            case 0:
              break; // Already on home
            case 1:
              Navigator.pushNamed(context, AppRoutes.listings);
              break;
            case 2:
              Navigator.pushNamed(context, AppRoutes.orders);
              break;
            case 3:
              Navigator.pushNamed(context, AppRoutes.settings);
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Market'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
      ),
    );
  }
}
