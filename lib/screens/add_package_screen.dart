import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:package_tracker/models/package_model.dart';
import 'package:package_tracker/providers/package_provider.dart';
import 'package:package_tracker/screens/qr_scanner_screen.dart';

class AddPackageScreen extends StatefulWidget {
  final Package? package;

  const AddPackageScreen({super.key, this.package});

  @override
  State<AddPackageScreen> createState() => _AddPackageScreenState();
}

class _AddPackageScreenState extends State<AddPackageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _trackingNumberController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _recipientNameController = TextEditingController();
  final _recipientAddressController = TextEditingController();
  final _senderNameController = TextEditingController();
  final _senderAddressController = TextEditingController();
  final _weightController = TextEditingController();
  final _dimensionsController = TextEditingController();
  final _serviceTypeController = TextEditingController();
  final _notesController = TextEditingController();

  Carrier _selectedCarrier = Carrier.other;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.package != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final package = widget.package!;
    _trackingNumberController.text = package.trackingNumber;
    _nameController.text = package.name;
    _descriptionController.text = package.description;
    _recipientNameController.text = package.recipientName ?? '';
    _recipientAddressController.text = package.recipientAddress ?? '';
    _senderNameController.text = package.senderName ?? '';
    _senderAddressController.text = package.senderAddress ?? '';
    _weightController.text = package.weight?.toString() ?? '';
    _dimensionsController.text = package.dimensions ?? '';
    _serviceTypeController.text = package.serviceType ?? '';
    _notesController.text = package.notes ?? '';
    _selectedCarrier = package.carrier;
  }

  @override
  void dispose() {
    _trackingNumberController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _recipientNameController.dispose();
    _recipientAddressController.dispose();
    _senderNameController.dispose();
    _senderAddressController.dispose();
    _weightController.dispose();
    _dimensionsController.dispose();
    _serviceTypeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.package != null ? 'Edit Package' : 'Add Package'),
        actions: [
          if (widget.package != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deletePackage,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tracking Number Section
              _buildSectionHeader('Tracking Information'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _trackingNumberController,
                      decoration: const InputDecoration(
                        labelText: 'Tracking Number',
                        hintText: 'Enter tracking number',
                        prefixIcon: Icon(Icons.qr_code),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a tracking number';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.qr_code_scanner),
                    onPressed: _scanQRCode,
                    tooltip: 'Scan QR Code',
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Package Details Section
              _buildSectionHeader('Package Details'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Package Name',
                  hintText: 'Enter package name',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a package name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Enter package description',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Carrier>(
                value: _selectedCarrier,
                decoration: const InputDecoration(
                  labelText: 'Carrier',
                ),
                items: Carrier.values.map((carrier) {
                  return DropdownMenuItem(
                    value: carrier,
                    child: Text(carrier.displayName),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCarrier = value!;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Recipient Information Section
              _buildSectionHeader('Recipient Information'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _recipientNameController,
                decoration: const InputDecoration(
                  labelText: 'Recipient Name',
                  hintText: 'Enter recipient name',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _recipientAddressController,
                decoration: const InputDecoration(
                  labelText: 'Recipient Address',
                  hintText: 'Enter recipient address',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Sender Information Section
              _buildSectionHeader('Sender Information'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _senderNameController,
                decoration: const InputDecoration(
                  labelText: 'Sender Name',
                  hintText: 'Enter sender name',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _senderAddressController,
                decoration: const InputDecoration(
                  labelText: 'Sender Address',
                  hintText: 'Enter sender address',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Package Specifications Section
              _buildSectionHeader('Package Specifications'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      decoration: const InputDecoration(
                        labelText: 'Weight (lbs)',
                        hintText: '0.0',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _dimensionsController,
                      decoration: const InputDecoration(
                        labelText: 'Dimensions',
                        hintText: 'L x W x H',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _serviceTypeController,
                decoration: const InputDecoration(
                  labelText: 'Service Type',
                  hintText: 'e.g., Ground, Express, Overnight',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Additional notes',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _savePackage,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(widget.package != null ? 'Update' : 'Add'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor,
      ),
    );
  }

  void _scanQRCode() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => const QRScannerScreen(),
      ),
    );

    if (result != null) {
      _trackingNumberController.text = result;
    }
  }

  void _savePackage() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final package = Package(
        id: widget.package?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        trackingNumber: _trackingNumberController.text.trim(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        carrier: _selectedCarrier,
        status: widget.package?.status ?? PackageStatus.pending,
        trackingEvents: widget.package?.trackingEvents ?? [],
        createdAt: widget.package?.createdAt ?? DateTime.now(),
        estimatedDelivery: widget.package?.estimatedDelivery,
        deliveredAt: widget.package?.deliveredAt,
        recipientName: _recipientNameController.text.trim().isEmpty
            ? null
            : _recipientNameController.text.trim(),
        recipientAddress: _recipientAddressController.text.trim().isEmpty
            ? null
            : _recipientAddressController.text.trim(),
        senderName: _senderNameController.text.trim().isEmpty
            ? null
            : _senderNameController.text.trim(),
        senderAddress: _senderAddressController.text.trim().isEmpty
            ? null
            : _senderAddressController.text.trim(),
        weight: _weightController.text.trim().isEmpty
            ? null
            : double.tryParse(_weightController.text.trim()),
        dimensions: _dimensionsController.text.trim().isEmpty
            ? null
            : _dimensionsController.text.trim(),
        serviceType: _serviceTypeController.text.trim().isEmpty
            ? null
            : _serviceTypeController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      final provider = Provider.of<PackageProvider>(context, listen: false);
      
      if (widget.package != null) {
        await provider.updatePackage(package);
      } else {
        await provider.addPackage(package);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.package != null
                  ? 'Package updated successfully'
                  : 'Package added successfully',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _deletePackage() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Package'),
        content: const Text('Are you sure you want to delete this package?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && widget.package != null) {
      final provider = Provider.of<PackageProvider>(context, listen: false);
      await provider.deletePackage(widget.package!.id);
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Package deleted successfully'),
          ),
        );
      }
    }
  }
}