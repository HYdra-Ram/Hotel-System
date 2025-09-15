import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomerDetailScreen extends StatefulWidget {
  final Map<String, dynamic>? customer;
  final bool isEditing;

  const CustomerDetailScreen({
    Key? key,
    this.customer,
    this.isEditing = false,
  }) : super(key: key);

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _companyController;
  late TextEditingController _notesController;

  bool _isEditing = false;
  String _customerType = 'Regular';
  bool _isActiveCustomer = true;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.isEditing;

    // Initialize controllers with existing data or empty values
    _nameController = TextEditingController(
      text: widget.customer?['name'] ?? '',
    );
    _emailController = TextEditingController(
      text: widget.customer?['email'] ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.customer?['phone'] ?? '',
    );
    _addressController = TextEditingController(
      text: widget.customer?['address'] ?? '',
    );
    _companyController = TextEditingController(
      text: widget.customer?['company'] ?? '',
    );
    _notesController = TextEditingController(
      text: widget.customer?['notes'] ?? '',
    );

    if (widget.customer != null) {
      _customerType = widget.customer!['type'] ?? 'Regular';
      _isActiveCustomer = widget.customer!['isActive'] ?? true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _companyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveCustomer() {
    if (_formKey.currentState!.validate()) {
      final customerData = {
        'id': widget.customer?['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'company': _companyController.text.trim(),
        'notes': _notesController.text.trim(),
        'type': _customerType,
        'isActive': _isActiveCustomer,
        'lastUpdated': DateTime.now().toIso8601String(),
      };

      // Return the customer data to the previous screen
      Navigator.of(context).pop(customerData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Customer saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _deleteCustomer() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Customer'),
          content: Text('Are you sure you want to delete ${_nameController.text}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop({'delete': true, 'id': widget.customer?['id']});
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNewCustomer = widget.customer == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isNewCustomer ? 'New Customer' : _nameController.text),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          if (!isNewCustomer && !_isEditing)
            IconButton(
              onPressed: _toggleEdit,
              icon: const Icon(Icons.edit),
            ),
          if (!isNewCustomer && !_isEditing)
            IconButton(
              onPressed: _deleteCustomer,
              icon: const Icon(Icons.delete),
            ),
          if (_isEditing || isNewCustomer)
            IconButton(
              onPressed: _saveCustomer,
              icon: const Icon(Icons.save),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Customer Status Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            _isActiveCustomer ? Icons.verified : Icons.pause_circle,
                            color: _isActiveCustomer ? Colors.green : Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isActiveCustomer ? 'Active Customer' : 'Inactive Customer',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const Spacer(),
                          if (_isEditing || isNewCustomer)
                            Switch(
                              value: _isActiveCustomer,
                              onChanged: (value) {
                                setState(() {
                                  _isActiveCustomer = value;
                                });
                              },
                            ),
                        ],
                      ),
                      if (!isNewCustomer && !_isEditing) ...[
                        const Divider(),
                        Row(
                          children: [
                            const Icon(Icons.schedule, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Last updated: ${widget.customer?['lastUpdated'] != null ? DateTime.parse(widget.customer!['lastUpdated']).toString().split('.')[0] : 'Unknown'}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Basic Information
              Text(
                'Basic Information',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                enabled: _isEditing || isNewCustomer,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                enabled: _isEditing || isNewCustomer,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                enabled: _isEditing || isNewCustomer,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _companyController,
                decoration: const InputDecoration(
                  labelText: 'Company',
                  prefixIcon: Icon(Icons.business),
                  border: OutlineInputBorder(),
                ),
                enabled: _isEditing || isNewCustomer,
              ),
              const SizedBox(height: 16),

              // Customer Type
              DropdownButtonFormField<String>(
                value: _customerType,
                decoration: const InputDecoration(
                  labelText: 'Customer Type',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Regular', child: Text('Regular')),
                  DropdownMenuItem(value: 'VIP', child: Text('VIP')),
                  DropdownMenuItem(value: 'Corporate', child: Text('Corporate')),
                  DropdownMenuItem(value: 'Wholesale', child: Text('Wholesale')),
                ],
                onChanged: (value) {
                  if (_isEditing || isNewCustomer) {
                    setState(() {
                      _customerType = value!;
                    });
                  }
                },
              ),
              const SizedBox(height: 24),

              // Address Information
              Text(
                'Address Information',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),

              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                enabled: _isEditing || isNewCustomer,
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Notes
              Text(
                'Notes',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),

              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Additional Notes',
                  prefixIcon: Icon(Icons.note),
                  border: OutlineInputBorder(),
                ),
                enabled: _isEditing || isNewCustomer,
                maxLines: 4,
              ),
              const SizedBox(height: 32),

              // Action Buttons
              if (_isEditing || isNewCustomer) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveCustomer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      isNewCustomer ? 'Create Customer' : 'Save Changes',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (!isNewCustomer)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _isEditing = false;
                        });
                      },
                      child: const Text('Cancel'),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}