import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:package_tracker/models/package_model.dart';
import 'package:package_tracker/providers/package_provider.dart';
import 'package:package_tracker/widgets/tracking_timeline.dart';
import 'package:package_tracker/widgets/package_info_card.dart';
import 'package:package_tracker/screens/add_package_screen.dart';

class PackageDetailScreen extends StatefulWidget {
  final String packageId;

  const PackageDetailScreen({super.key, required this.packageId});

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  bool _isRefreshing = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<PackageProvider>(
      builder: (context, provider, child) {
        final package = provider.getPackageById(widget.packageId);
        
        if (package == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Package Not Found'),
            ),
            body: const Center(
              child: Text('Package not found'),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(package.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _isRefreshing ? null : () => _refreshPackage(provider),
              ),
              PopupMenuButton<String>(
                onSelected: (value) => _handleMenuAction(value, package, provider),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'share',
                    child: ListTile(
                      leading: Icon(Icons.share),
                      title: Text('Share'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Edit'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete, color: Colors.red),
                      title: Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Package Status Card
                _buildStatusCard(package),
                const SizedBox(height: 16),

                // Package Information
                PackageInfoCard(package: package),
                const SizedBox(height: 16),

                // Tracking Timeline
                if (package.trackingEvents.isNotEmpty) ...[
                  Text(
                    'Tracking History',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TrackingTimeline(events: package.trackingEvents),
                  const SizedBox(height: 16),
                ],

                // Delivery Information
                if (package.estimatedDelivery != null || package.deliveredAt != null)
                  _buildDeliveryInfo(package),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusCard(Package package) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: package.status.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    package.status.icon,
                    color: package.status.color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        package.status.displayName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: package.status.color,
                        ),
                      ),
                      Text(
                        package.trackingNumber,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (_isRefreshing)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'Carrier',
                    package.carrier.displayName,
                    Icons.local_shipping,
                  ),
                ),
                if (package.estimatedDelivery != null)
                  Expanded(
                    child: _buildInfoItem(
                      'Est. Delivery',
                      _formatDate(package.estimatedDelivery!),
                      Icons.schedule,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryInfo(Package package) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delivery Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (package.deliveredAt != null) ...[
              _buildDeliveryItem(
                'Delivered',
                _formatDate(package.deliveredAt!),
                Icons.check_circle,
                Colors.green,
              ),
              const SizedBox(height: 12),
            ],
            if (package.estimatedDelivery != null) ...[
              _buildDeliveryItem(
                'Estimated Delivery',
                _formatDate(package.estimatedDelivery!),
                Icons.schedule,
                Colors.blue,
              ),
              const SizedBox(height: 12),
            ],
            if (package.recipientName != null) ...[
              _buildDeliveryItem(
                'Recipient',
                package.recipientName!,
                Icons.person,
                Colors.grey,
              ),
              const SizedBox(height: 12),
            ],
            if (package.recipientAddress != null) ...[
              _buildDeliveryItem(
                'Address',
                package.recipientAddress!,
                Icons.location_on,
                Colors.grey,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryItem(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;
    
    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference > 1) {
      return 'In $difference days';
    } else {
      return 'Overdue';
    }
  }

  void _refreshPackage(PackageProvider provider) async {
    setState(() {
      _isRefreshing = true;
    });

    try {
      await provider.refreshPackage(widget.packageId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Package refreshed successfully'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error refreshing package: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  void _handleMenuAction(String action, Package package, PackageProvider provider) {
    switch (action) {
      case 'share':
        _sharePackage(package);
        break;
      case 'edit':
        _editPackage(package);
        break;
      case 'delete':
        _deletePackage(package, provider);
        break;
    }
  }

  void _sharePackage(Package package) {
    // Implement sharing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Share feature coming soon'),
      ),
    );
  }

  void _editPackage(Package package) {
    // Navigate to edit screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPackageScreen(package: package),
      ),
    );
  }

  void _deletePackage(Package package, PackageProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Package'),
        content: const Text('Are you sure you want to delete this package?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.deletePackage(package.id);
              if (mounted) {
                Navigator.pop(context);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Package deleted successfully'),
                    ),
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}