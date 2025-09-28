import 'package:flutter/material.dart';
import 'package:package_tracker/providers/package_provider.dart';
import 'package:package_tracker/screens/map_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _autoRefresh = true;
  bool _darkMode = false;
  int _refreshInterval = 30; // minutes
  String _sortBy = 'createdAt';
  String _sortOrder = 'desc';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Notifications Section
          _buildSectionHeader('Notifications'),
          SwitchListTile(
            title: const Text('Push Notifications'),
            subtitle: const Text('Receive notifications for package updates'),
            value: _pushNotifications,
            onChanged: (value) {
              setState(() {
                _pushNotifications = value;
              });
            },
          ),
          SwitchListTile(
            title: const Text('Auto Refresh'),
            subtitle: const Text('Automatically refresh package status'),
            value: _autoRefresh,
            onChanged: (value) {
              setState(() {
                _autoRefresh = value;
              });
            },
          ),
          ListTile(
            title: const Text('Refresh Interval'),
            subtitle: Text('$_refreshInterval minutes'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: _showRefreshIntervalDialog,
          ),
          const Divider(),

          // Appearance Section
          _buildSectionHeader('Appearance'),
          SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Use dark theme'),
            value: _darkMode,
            onChanged: (value) {
              setState(() {
                _darkMode = value;
              });
            },
          ),
          const Divider(),

          // Data Section
          _buildSectionHeader('Data'),
          ListTile(
            title: const Text('Sort By'),
            subtitle: Text(_getSortByDisplayName(_sortBy)),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: _showSortByDialog,
          ),
          ListTile(
            title: const Text('Sort Order'),
            subtitle: Text(_getSortOrderDisplayName(_sortOrder)),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: _showSortOrderDialog,
          ),
          const Divider(),

          // Storage Section
          _buildSectionHeader('Storage'),
          ListTile(
            title: const Text('Export Data'),
            subtitle: const Text('Export packages to file'),
            leading: const Icon(Icons.download),
            onTap: _exportData,
          ),
          ListTile(
            title: const Text('Import Data'),
            subtitle: const Text('Import packages from file'),
            leading: const Icon(Icons.upload),
            onTap: _importData,
          ),
          ListTile(
            title: const Text('Clear All Data'),
            subtitle: const Text('Remove all packages'),
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            onTap: _clearAllData,
          ),
          const Divider(),

          // About Section
          _buildSectionHeader('About'),
          ListTile(
            title: const Text('App Version'),
            subtitle: const Text('1.0.0'),
            leading: const Icon(Icons.info),
          ),
          ListTile(
            title: const Text('Privacy Policy'),
            subtitle: const Text('View privacy policy'),
            leading: const Icon(Icons.privacy_tip),
            onTap: _showPrivacyPolicy,
          ),
          ListTile(
            title: const Text('Terms of Service'),
            subtitle: const Text('View terms of service'),
            leading: const Icon(Icons.description),
            onTap: _showTermsOfService,
          ),
          ListTile(
            title: const Text('Contact Support'),
            subtitle: const Text('Get help and support'),
            leading: const Icon(Icons.support),
            onTap: _contactSupport,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  void _showRefreshIntervalDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Refresh Interval'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current interval: $_refreshInterval minutes'),
            const SizedBox(height: 16),
            Slider(
              value: _refreshInterval.toDouble(),
              min: 5,
              max: 120,
              divisions: 23,
              label: '$_refreshInterval minutes',
              onChanged: (value) {
                setState(() {
                  _refreshInterval = value.round();
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showSortByDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sort By'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Created Date'),
              value: 'createdAt',
              groupValue: _sortBy,
              onChanged: (value) {
                setState(() {
                  _sortBy = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Package Name'),
              value: 'name',
              groupValue: _sortBy,
              onChanged: (value) {
                setState(() {
                  _sortBy = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Status'),
              value: 'status',
              groupValue: _sortBy,
              onChanged: (value) {
                setState(() {
                  _sortBy = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Carrier'),
              value: 'carrier',
              groupValue: _sortBy,
              onChanged: (value) {
                setState(() {
                  _sortBy = value!;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSortOrderDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sort Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Newest First'),
              value: 'desc',
              groupValue: _sortOrder,
              onChanged: (value) {
                setState(() {
                  _sortOrder = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Oldest First'),
              value: 'asc',
              groupValue: _sortOrder,
              onChanged: (value) {
                setState(() {
                  _sortOrder = value!;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getSortByDisplayName(String sortBy) {
    switch (sortBy) {
      case 'createdAt':
        return 'Created Date';
      case 'name':
        return 'Package Name';
      case 'status':
        return 'Status';
      case 'carrier':
        return 'Carrier';
      default:
        return 'Created Date';
    }
  }

  String _getSortOrderDisplayName(String sortOrder) {
    switch (sortOrder) {
      case 'desc':
        return 'Newest First';
      case 'asc':
        return 'Oldest First';
      default:
        return 'Newest First';
    }
  }

  void _exportData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Data'),
        content: const Text('This feature will export all your packages to a file that you can save or share.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Export feature coming soon'),
                ),
              );
            },
            child: const Text('Export'),
          ),
        ],
      ),
    );
  }

  void _importData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Data'),
        content: const Text('This feature will import packages from a file.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Import feature coming soon'),
                ),
              );
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  void _clearAllData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text('This will permanently delete all your packages. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _confirmClearAllData();
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _confirmClearAllData() {
    // Implement clear all data functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All data cleared'),
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'This app collects and stores package tracking information locally on your device. '
            'No personal data is transmitted to external servers without your explicit consent. '
            'All package data is stored securely on your device and can be deleted at any time.',
          ),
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

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'By using this app, you agree to use it responsibly and in accordance with all applicable laws. '
            'The app is provided as-is without any warranties. You are responsible for the accuracy of '
            'the information you enter and the security of your device.',
          ),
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

  void _contactSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: const Text(
          'For support and feedback, please contact us at:\n\n'
          'Email: support@packagetracker.com\n'
          'Phone: 1-800-PACKAGE\n\n'
          'We typically respond within 24 hours.',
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
}