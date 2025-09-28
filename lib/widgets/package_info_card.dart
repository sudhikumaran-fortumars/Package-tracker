import 'package:flutter/material.dart';
import 'package:package_tracker/models/package_model.dart';

class PackageInfoCard extends StatelessWidget {
  final Package package;

  const PackageInfoCard({super.key, required this.package});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Package Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Basic Information
            _buildInfoRow('Name', package.name),
            _buildInfoRow('Tracking Number', package.trackingNumber),
            _buildInfoRow('Description', package.description),
            _buildInfoRow('Carrier', package.carrier.displayName),
            _buildInfoRow('Status', package.status.displayName),
            
            if (package.serviceType != null)
              _buildInfoRow('Service Type', package.serviceType!),
            
            const SizedBox(height: 16),
            
            // Recipient Information
            if (package.recipientName != null || package.recipientAddress != null) ...[
              Text(
                'Recipient Information',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              if (package.recipientName != null)
                _buildInfoRow('Name', package.recipientName!),
              if (package.recipientAddress != null)
                _buildInfoRow('Address', package.recipientAddress!),
              const SizedBox(height: 16),
            ],
            
            // Sender Information
            if (package.senderName != null || package.senderAddress != null) ...[
              Text(
                'Sender Information',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              if (package.senderName != null)
                _buildInfoRow('Name', package.senderName!),
              if (package.senderAddress != null)
                _buildInfoRow('Address', package.senderAddress!),
              const SizedBox(height: 16),
            ],
            
            // Package Specifications
            if (package.weight != null || package.dimensions != null) ...[
              Text(
                'Package Specifications',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              if (package.weight != null)
                _buildInfoRow('Weight', '${package.weight!.toStringAsFixed(1)} lbs'),
              if (package.dimensions != null)
                _buildInfoRow('Dimensions', package.dimensions!),
              const SizedBox(height: 16),
            ],
            
            // Timeline Information
            Text(
              'Timeline',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            _buildInfoRow('Created', _formatDate(package.createdAt)),
            if (package.estimatedDelivery != null)
              _buildInfoRow('Estimated Delivery', _formatDate(package.estimatedDelivery!)),
            if (package.deliveredAt != null)
              _buildInfoRow('Delivered', _formatDate(package.deliveredAt!)),
            
            if (package.notes != null) ...[
              const SizedBox(height: 16),
              Text(
                'Notes',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  package.notes!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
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
    } else if (difference == -1) {
      return 'Yesterday';
    } else {
      return '${difference.abs()} days ago';
    }
  }
}

class PackageInfoGrid extends StatelessWidget {
  final Package package;

  const PackageInfoGrid({super.key, required this.package});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 2.5,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildInfoCard(
          context,
          'Tracking Number',
          package.trackingNumber,
          Icons.qr_code,
          Colors.blue,
        ),
        _buildInfoCard(
          context,
          'Status',
          package.status.displayName,
          package.status.icon,
          package.status.color,
        ),
        _buildInfoCard(
          context,
          'Carrier',
          package.carrier.displayName,
          Icons.local_shipping,
          Colors.orange,
        ),
        if (package.estimatedDelivery != null)
          _buildInfoCard(
            context,
            'Est. Delivery',
            _formatDate(package.estimatedDelivery!),
            Icons.schedule,
            Colors.green,
          ),
      ],
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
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
}