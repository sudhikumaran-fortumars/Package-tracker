import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:package_tracker/providers/package_provider.dart';
import 'package:package_tracker/providers/auth_provider.dart';
import 'package:package_tracker/models/package_model.dart';
import 'package:package_tracker/screens/add_package_screen.dart';
import 'package:package_tracker/screens/search_screen.dart';
import 'package:package_tracker/screens/settings_screen.dart';
import 'package:package_tracker/widgets/package_card.dart';
import 'package:package_tracker/widgets/quick_stats_card.dart';
import 'package:package_tracker/widgets/status_filter_chips.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Package Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SearchScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _showLogoutDialog(context);
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
            child: const Icon(Icons.more_vert),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'In Transit'),
            Tab(text: 'Delivered'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Quick Stats
          const QuickStatsCard(),

          // Filter Chips
          const StatusFilterChips(),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPackageList(),
                _buildInTransitList(),
                _buildDeliveredList(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddPackageScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildPackageList() {
    return Consumer<PackageProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.packages.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () => provider.refreshAllPackages(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.packages.length,
            itemBuilder: (context, index) {
              final package = provider.packages[index];
              return PackageCard(
                package: package,
                onTap: () => _showPackageDetails(context, package),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildInTransitList() {
    return Consumer<PackageProvider>(
      builder: (context, provider, child) {
        final inTransitPackages =
            provider.getPackagesByStatus(PackageStatus.inTransit);

        if (inTransitPackages.isEmpty) {
          return _buildEmptyState('No packages in transit');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: inTransitPackages.length,
          itemBuilder: (context, index) {
            final package = inTransitPackages[index];
            return PackageCard(
              package: package,
              onTap: () => _showPackageDetails(context, package),
            );
          },
        );
      },
    );
  }

  Widget _buildDeliveredList() {
    return Consumer<PackageProvider>(
      builder: (context, provider, child) {
        final deliveredPackages =
            provider.getPackagesByStatus(PackageStatus.delivered);

        if (deliveredPackages.isEmpty) {
          return _buildEmptyState('No delivered packages');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: deliveredPackages.length,
          itemBuilder: (context, index) {
            final package = deliveredPackages[index];
            return PackageCard(
              package: package,
              onTap: () => _showPackageDetails(context, package),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState([String? message]) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_shipping,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message ?? 'No packages yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first package to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddPackageScreen()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add Package'),
          ),
        ],
      ),
    );
  }

  void _showPackageDetails(BuildContext context, Package package) {
    // Navigate to package detail screen
    // This would be implemented in a separate screen
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(package.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tracking: ${package.trackingNumber}'),
            Text('Status: ${package.status.displayName}'),
            Text('Carrier: ${package.carrier.displayName}'),
            if (package.estimatedDelivery != null)
              Text(
                  'Estimated Delivery: ${package.estimatedDelivery!.toString().split(' ')[0]}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final authProvider =
                  Provider.of<AuthProvider>(context, listen: false);
              await authProvider.signOut();
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
