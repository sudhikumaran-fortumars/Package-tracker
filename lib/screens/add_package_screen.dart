import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:package_tracker/models/package_model.dart';
import 'package:package_tracker/providers/package_provider.dart';
import 'package:package_tracker/screens/qr_scanner_screen.dart';
import 'dart:convert';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

class AddPackageScreen extends StatefulWidget {
  final Package? package;

  const AddPackageScreen({super.key, this.package});

  @override
  State<AddPackageScreen> createState() => _AddPackageScreenState();
}

class _AddPackageScreenState extends State<AddPackageScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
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
  bool _isDarkMode = false;
  double _formProgress = 0.0;

  // Animation controllers
  late AnimationController _animationController;
  late AnimationController _progressController;
  late AnimationController _microInteractionController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _progressAnimation;
  late Animation<double> _scaleAnimation;

  // Form state management
  List<Map<String, dynamic>> _formHistory = [];
  int _historyIndex = -1;
  bool _hasUnsavedChanges = false;
  Timer? _autoSaveTimer;

  // Smart features
  List<String> _serviceTypeSuggestions = [];
  String? _detectedCarrier;
  bool _isListening = false;
  TextEditingController? _currentListeningController;

  // Connectivity
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeAnimations();
    _initializeForm();
    _loadUserPreferences();
    _setupAutoSave();
    _initializeSmartFeatures();

    if (widget.package != null) {
      _populateFields();
    }
    _animationController.forward();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _microInteractionController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
          parent: _microInteractionController, curve: Curves.elasticOut),
    );
  }

  void _initializeForm() {
    _addToHistory();
    _setupTextControllers();
  }

  void _setupTextControllers() {
    _trackingNumberController.addListener(_onFieldChanged);
    _nameController.addListener(_onFieldChanged);
    _descriptionController.addListener(_onFieldChanged);
    _recipientNameController.addListener(_onFieldChanged);
    _recipientAddressController.addListener(_onFieldChanged);
    _senderNameController.addListener(_onFieldChanged);
    _senderAddressController.addListener(_onFieldChanged);
    _weightController.addListener(_onFieldChanged);
    _dimensionsController.addListener(_onFieldChanged);
    _serviceTypeController.addListener(_onFieldChanged);
    _notesController.addListener(_onFieldChanged);
  }

  void _setupAutoSave() {
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_hasUnsavedChanges) {
        _autoSaveForm();
      }
    });
  }

  void _initializeSmartFeatures() {
    _serviceTypeSuggestions = [
      'Ground',
      'Express',
      'Overnight',
      'Priority',
      'Standard',
      'Next Day Air',
      '2nd Day Air',
      '3 Day Select',
      'Freight'
    ];
  }

  void _loadUserPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('dark_mode') ?? false;
    });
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
    WidgetsBinding.instance.removeObserver(this);
    _animationController.dispose();
    _progressController.dispose();
    _microInteractionController.dispose();
    _autoSaveTimer?.cancel();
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
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _hasUnsavedChanges) {
      _autoSaveForm();
    }
  }

  // Smart Form Features
  void _onFieldChanged() {
    if (!_hasUnsavedChanges) {
      setState(() {
        _hasUnsavedChanges = true;
      });
    }
    _updateFormProgress();
    _detectCarrierFromTracking();
    _triggerMicroInteraction();
  }

  void _updateFormProgress() {
    int filledFields = 0;
    int totalFields = 11;

    if (_trackingNumberController.text.isNotEmpty) filledFields++;
    if (_nameController.text.isNotEmpty) filledFields++;
    if (_descriptionController.text.isNotEmpty) filledFields++;
    if (_recipientNameController.text.isNotEmpty) filledFields++;
    if (_recipientAddressController.text.isNotEmpty) filledFields++;
    if (_senderNameController.text.isNotEmpty) filledFields++;
    if (_senderAddressController.text.isNotEmpty) filledFields++;
    if (_weightController.text.isNotEmpty) filledFields++;
    if (_dimensionsController.text.isNotEmpty) filledFields++;
    if (_serviceTypeController.text.isNotEmpty) filledFields++;
    if (_notesController.text.isNotEmpty) filledFields++;

    setState(() {
      _formProgress = filledFields / totalFields;
    });
    _progressController.animateTo(_formProgress);
  }

  void _triggerMicroInteraction() {
    _microInteractionController.forward().then((_) {
      _microInteractionController.reverse();
    });
  }

  void _detectCarrierFromTracking() {
    final trackingNumber = _trackingNumberController.text;
    if (trackingNumber.isEmpty) return;

    String? detectedCarrier;
    if (trackingNumber.startsWith('1Z')) {
      detectedCarrier = 'UPS';
    } else if (trackingNumber.startsWith(RegExp(r'^\d{12}$'))) {
      detectedCarrier = 'FedEx';
    } else if (trackingNumber.startsWith(RegExp(r'^\d{20}$'))) {
      detectedCarrier = 'USPS';
    } else if (trackingNumber.startsWith('DHL')) {
      detectedCarrier = 'DHL';
    }

    if (detectedCarrier != null && _detectedCarrier != detectedCarrier) {
      setState(() {
        _detectedCarrier = detectedCarrier;
      });
      _showCarrierDetectionSnackBar(detectedCarrier);
    }
  }

  void _showCarrierDetectionSnackBar(String carrier) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.white),
            SizedBox(width: 8),
            Text('Detected $carrier tracking number'),
          ],
        ),
        backgroundColor: Theme.of(context).primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        action: SnackBarAction(
          label: 'Apply',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _selectedCarrier = Carrier.values.firstWhere(
                (c) => c.displayName.toLowerCase() == carrier.toLowerCase(),
                orElse: () => Carrier.other,
              );
            });
          },
        ),
      ),
    );
  }

  // Auto-save functionality
  void _autoSaveForm() async {
    if (!_hasUnsavedChanges) return;

    final formData = _getFormData();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('form_draft', jsonEncode(formData));

    setState(() {
      _hasUnsavedChanges = false;
    });
  }

  Map<String, dynamic> _getFormData() {
    return {
      'trackingNumber': _trackingNumberController.text,
      'name': _nameController.text,
      'description': _descriptionController.text,
      'recipientName': _recipientNameController.text,
      'recipientAddress': _recipientAddressController.text,
      'senderName': _senderNameController.text,
      'senderAddress': _senderAddressController.text,
      'weight': _weightController.text,
      'dimensions': _dimensionsController.text,
      'serviceType': _serviceTypeController.text,
      'notes': _notesController.text,
      'carrier': _selectedCarrier.name,
    };
  }

  // Undo/Redo functionality
  void _addToHistory() {
    final currentState = _getFormData();
    if (_historyIndex < _formHistory.length - 1) {
      _formHistory = _formHistory.sublist(0, _historyIndex + 1);
    }
    _formHistory.add(currentState);
    _historyIndex = _formHistory.length - 1;

    // Limit history to 50 states
    if (_formHistory.length > 50) {
      _formHistory.removeAt(0);
      _historyIndex--;
    }
  }

  void _undo() {
    if (_historyIndex > 0) {
      _historyIndex--;
      _restoreFormState(_formHistory[_historyIndex]);
      _triggerHapticFeedback();
    }
  }

  void _redo() {
    if (_historyIndex < _formHistory.length - 1) {
      _historyIndex++;
      _restoreFormState(_formHistory[_historyIndex]);
      _triggerHapticFeedback();
    }
  }

  void _restoreFormState(Map<String, dynamic> state) {
    _trackingNumberController.text = state['trackingNumber'] ?? '';
    _nameController.text = state['name'] ?? '';
    _descriptionController.text = state['description'] ?? '';
    _recipientNameController.text = state['recipientName'] ?? '';
    _recipientAddressController.text = state['recipientAddress'] ?? '';
    _senderNameController.text = state['senderName'] ?? '';
    _senderAddressController.text = state['senderAddress'] ?? '';
    _weightController.text = state['weight'] ?? '';
    _dimensionsController.text = state['dimensions'] ?? '';
    _serviceTypeController.text = state['serviceType'] ?? '';
    _notesController.text = state['notes'] ?? '';

    final carrierName = state['carrier'] ?? 'other';
    _selectedCarrier = Carrier.values.firstWhere(
      (c) => c.name == carrierName,
      orElse: () => Carrier.other,
    );
  }

  // Voice input functionality (simplified without external dependencies)
  void _startListening(TextEditingController controller) {
    _showSnackBar('Voice input feature requires additional setup');
    // In a real implementation, you would integrate with speech_to_text package
  }

  void _stopListening() {
    setState(() {
      _isListening = false;
      _currentListeningController = null;
    });
  }

  // Haptic feedback
  void _triggerHapticFeedback() {
    HapticFeedback.lightImpact();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: _isDarkMode ? colorScheme.surface : colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        title: Row(
          children: [
            Text(
              widget.package != null ? 'Edit Package' : 'Add Package',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (!_isOnline) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_off, size: 16, color: colorScheme.error),
                    const SizedBox(width: 4),
                    Text('Offline',
                        style:
                            TextStyle(fontSize: 12, color: colorScheme.error)),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          // Undo/Redo buttons
          IconButton(
            icon: Icon(Icons.undo,
                color: _historyIndex > 0
                    ? colorScheme.primary
                    : colorScheme.outline),
            onPressed: _historyIndex > 0 ? _undo : null,
            tooltip: 'Undo',
          ),
          IconButton(
            icon: Icon(Icons.redo,
                color: _historyIndex < _formHistory.length - 1
                    ? colorScheme.primary
                    : colorScheme.outline),
            onPressed: _historyIndex < _formHistory.length - 1 ? _redo : null,
            tooltip: 'Redo',
          ),
          // Theme toggle
          IconButton(
            icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: _toggleTheme,
            tooltip: 'Toggle Theme',
          ),
          if (widget.package != null)
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                color: colorScheme.error,
              ),
              onPressed: _deletePackage,
              tooltip: 'Delete Package',
            ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Column(
            children: [
              // Progress indicator
              _buildProgressIndicator(),
              // Form content
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tracking Number Section
                        _buildModernCard(
                          title: 'Tracking Information',
                          icon: Icons.qr_code_2,
                          children: [
                            _buildModernTextField(
                              controller: _trackingNumberController,
                              label: 'Tracking Number',
                              hint: 'Enter tracking number',
                              icon: Icons.qr_code,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a tracking number';
                                }
                                return null;
                              },
                              suffix: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_isListening &&
                                      _currentListeningController ==
                                          _trackingNumberController)
                                    IconButton(
                                      icon: Icon(Icons.mic,
                                          color: colorScheme.error),
                                      onPressed: _stopListening,
                                      tooltip: 'Stop Listening',
                                    )
                                  else
                                    IconButton(
                                      icon: Icon(Icons.mic,
                                          color: colorScheme.primary),
                                      onPressed: () => _startListening(
                                          _trackingNumberController),
                                      tooltip: 'Voice Input',
                                    ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.qr_code_scanner,
                                      color: colorScheme.primary,
                                    ),
                                    onPressed: _scanQRCode,
                                    tooltip: 'Scan QR Code',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Package Details Section
                        _buildModernCard(
                          title: 'Package Details',
                          icon: Icons.inventory_2_outlined,
                          children: [
                            _buildModernTextField(
                              controller: _nameController,
                              label: 'Package Name',
                              hint: 'Enter package name',
                              icon: Icons.label_outline,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a package name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _descriptionController,
                              label: 'Description',
                              hint: 'Enter package description',
                              icon: Icons.description_outlined,
                              maxLines: 2,
                            ),
                            const SizedBox(height: 16),
                            _buildModernDropdown(),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Recipient Information Section
                        _buildModernCard(
                          title: 'Recipient Information',
                          icon: Icons.person_outline,
                          children: [
                            _buildModernTextField(
                              controller: _recipientNameController,
                              label: 'Recipient Name',
                              hint: 'Enter recipient name',
                              icon: Icons.person,
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _recipientAddressController,
                              label: 'Recipient Address',
                              hint: 'Enter recipient address',
                              icon: Icons.location_on_outlined,
                              maxLines: 2,
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Sender Information Section
                        _buildModernCard(
                          title: 'Sender Information',
                          icon: Icons.send_outlined,
                          children: [
                            _buildModernTextField(
                              controller: _senderNameController,
                              label: 'Sender Name',
                              hint: 'Enter sender name',
                              icon: Icons.person,
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _senderAddressController,
                              label: 'Sender Address',
                              hint: 'Enter sender address',
                              icon: Icons.location_on_outlined,
                              maxLines: 2,
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Package Specifications Section
                        _buildModernCard(
                          title: 'Package Specifications',
                          icon: Icons.straighten_outlined,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildModernTextField(
                                    controller: _weightController,
                                    label: 'Weight (lbs)',
                                    hint: '0.0',
                                    icon: Icons.monitor_weight_outlined,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                          RegExp(r'^\d*\.?\d*')),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildModernTextField(
                                    controller: _dimensionsController,
                                    label: 'Dimensions',
                                    hint: 'L x W x H',
                                    icon: Icons.aspect_ratio_outlined,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _serviceTypeController,
                              label: 'Service Type',
                              hint: 'e.g., Ground, Express, Overnight',
                              icon: Icons.local_shipping_outlined,
                              suggestions: _serviceTypeSuggestions,
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _notesController,
                              label: 'Notes',
                              hint: 'Additional notes',
                              icon: Icons.note_outlined,
                              maxLines: 3,
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        // Action Buttons
                        _buildActionButtons(),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Form Progress',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${(_formProgress * 100).toInt()}%',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return LinearProgressIndicator(
                value: _formProgress,
                backgroundColor: colorScheme.outline.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  colorScheme.primary,
                ),
                borderRadius: BorderRadius.circular(4),
              );
            },
          ),
        ],
      ),
    );
  }

  void _toggleTheme() async {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _isDarkMode);

    _triggerHapticFeedback();
  }

  Widget _buildModernCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.12),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    Widget? suffix,
    int maxLines = 1,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool enableVoiceInput = true,
    List<String>? suggestions,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _microInteractionController.isAnimating
              ? _scaleAnimation.value
              : 1.0,
          child: Column(
            children: [
              TextFormField(
                controller: controller,
                validator: validator,
                maxLines: maxLines,
                keyboardType: keyboardType,
                inputFormatters: inputFormatters,
                style: theme.textTheme.bodyLarge,
                onChanged: (value) {
                  _onFieldChanged();
                  if (suggestions != null && value.isNotEmpty) {
                    _showSuggestions(value, suggestions);
                  }
                },
                decoration: InputDecoration(
                  labelText: label,
                  hintText: hint,
                  prefixIcon: Icon(
                    icon,
                    color: colorScheme.primary.withOpacity(0.7),
                    size: 20,
                  ),
                  suffixIcon:
                      _buildSuffixIcons(controller, suffix, enableVoiceInput),
                  filled: true,
                  fillColor: _isDarkMode
                      ? colorScheme.surfaceVariant.withOpacity(0.1)
                      : colorScheme.surfaceVariant.withOpacity(0.3),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colorScheme.outline.withOpacity(0.3),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colorScheme.outline.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colorScheme.error,
                    ),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colorScheme.error,
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  labelStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant.withOpacity(0.6),
                  ),
                ),
              ),
              if (suggestions != null && controller.text.isNotEmpty)
                _buildSuggestionsList(controller, suggestions),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSuffixIcons(TextEditingController controller,
      Widget? customSuffix, bool enableVoiceInput) {
    final colorScheme = Theme.of(context).colorScheme;

    List<Widget> icons = [];

    if (enableVoiceInput) {
      icons.add(
        _isListening && _currentListeningController == controller
            ? IconButton(
                icon: Icon(Icons.mic, color: colorScheme.error),
                onPressed: _stopListening,
                tooltip: 'Stop Listening',
              )
            : IconButton(
                icon: Icon(Icons.mic, color: colorScheme.primary),
                onPressed: () => _startListening(controller),
                tooltip: 'Voice Input',
              ),
      );
    }

    if (customSuffix != null) {
      icons.add(customSuffix);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: icons,
    );
  }

  Widget _buildSuggestionsList(
      TextEditingController controller, List<String> suggestions) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filteredSuggestions = suggestions
        .where((suggestion) =>
            suggestion.toLowerCase().contains(controller.text.toLowerCase()))
        .take(3)
        .toList();

    if (filteredSuggestions.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: filteredSuggestions.map((suggestion) {
          return ListTile(
            dense: true,
            title: Text(
              suggestion,
              style: theme.textTheme.bodyMedium,
            ),
            onTap: () {
              controller.text = suggestion;
              _addToHistory();
            },
          );
        }).toList(),
      ),
    );
  }

  void _showSuggestions(String query, List<String> suggestions) {
    // This method can be enhanced to show a more sophisticated suggestion UI
  }

  Widget _buildModernDropdown() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.3),
        ),
      ),
      child: DropdownButtonFormField<Carrier>(
        value: _selectedCarrier,
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.local_shipping_outlined,
            color: colorScheme.primary.withOpacity(0.7),
            size: 20,
          ),
          labelText: 'Carrier',
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          labelStyle: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        items: Carrier.values.map((carrier) {
          return DropdownMenuItem(
            value: carrier,
            child: Text(
              carrier.displayName,
              style: theme.textTheme.bodyLarge,
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _selectedCarrier = value!;
          });
        },
        dropdownColor: colorScheme.surface,
        style: theme.textTheme.bodyLarge,
      ),
    );
  }

  Widget _buildActionButtons() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outline.withOpacity(0.3),
              ),
            ),
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Cancel',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary,
                  colorScheme.primary.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _savePackage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : Text(
                      widget.package != null ? 'Update Package' : 'Add Package',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onPrimary,
                      ),
                    ),
            ),
          ),
        ),
      ],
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
        id: widget.package?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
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
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Package deleted successfully'),
            ),
          );
        }
      }
    }
  }
}
