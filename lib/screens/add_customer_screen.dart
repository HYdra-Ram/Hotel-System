
// lib/screens/add_customer_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/language_provider.dart';
import '../models/customer.dart';
import '../services/sqlite_service.dart';
import '../services/firebase_service.dart';

class AddCustomerScreen extends StatefulWidget {
  @override
  _AddCustomerScreenState createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  bool _isLoading = false;

  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _idNumberController = TextEditingController();
  final _roomNumberController = TextEditingController();
  final _noOfGuestsController = TextEditingController();
  final _amountController = TextEditingController();
  final _transactionController = TextEditingController();

  // Dropdown values
  String _selectedGender = 'Male';
  String _selectedCity = 'Mumbai';
  String _selectedState = 'Maharashtra';
  String _selectedCountry = 'India';
  String _selectedIdType = 'Aadhar';
  String _selectedRoomType = 'Single';
  String _selectedBookingStatus = 'Confirmed';
  String _selectedPaymentMode = 'Cash';
  String _selectedPaymentStatus = 'Pending';

  DateTime _selectedDob = DateTime.now().subtract(Duration(days: 18 * 365));
  DateTime _checkInDate = DateTime.now();
  DateTime _checkOutDate = DateTime.now().add(Duration(days: 1));

  File? _capturedPhoto;
  File? _idProofImage;

  final List<String> _cities = ['Mumbai', 'Delhi', 'Bangalore', 'Chennai', 'Kolkata', 'Pune', 'Hyderabad'];
  final List<String> _states = ['Maharashtra', 'Delhi', 'Karnataka', 'Tamil Nadu', 'West Bengal', 'Telangana'];
  final List<String> _countries = ['India', 'USA', 'UK', 'Canada', 'Australia'];
  final List<String> _idTypes = ['Aadhar', 'Passport', 'Driving License', 'PAN', 'Other'];
  final List<String> _roomTypes = ['Single', 'Double', 'Suite', 'Deluxe'];
  final List<String> _bookingStatuses = ['Confirmed', 'Checked-In', 'Checked-Out', 'Cancelled'];
  final List<String> _paymentModes = ['Cash', 'Card', 'UPI', 'Online'];
  final List<String> _paymentStatuses = ['Pending', 'Paid', 'Refunded'];

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _pincodeController.dispose();
    _idNumberController.dispose();
    _roomNumberController.dispose();
    _noOfGuestsController.dispose();
    _amountController.dispose();
    _transactionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      maxHeight: 600,
      imageQuality: 85,
    );

    if (photo != null) {
      setState(() {
        _capturedPhoto = File(photo.path);
      });
    }
  }

  Future<void> _pickIdProof() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 600,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _idProofImage = File(image.path);
      });
    }
  }

  int _calculateAge(DateTime birthDate) {
    DateTime currentDate = DateTime.now();
    int age = currentDate.year - birthDate.year;
    int month1 = currentDate.month;
    int month2 = birthDate.month;
    if (month2 > month1) {
      age--;
    } else if (month1 == month2) {
      int day1 = currentDate.day;
      int day2 = birthDate.day;
      if (day2 > day1) {
        age--;
      }
    }
    return age;
  }

  Future<void> _saveCustomer() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all required fields'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final customer = Customer(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        gender: _selectedGender,
        dateOfBirth: _selectedDob,
        age: _calculateAge(_selectedDob),
        phoneNumber: _phoneController.text,
        email: _emailController.text,
        address: _addressController.text,
        city: _selectedCity,
        state: _selectedState,
        country: _selectedCountry,
        pincode: _pincodeController.text,
        idType: _selectedIdType,
        idNumber: _idNumberController.text,
        idProofImagePath: _idProofImage?.path,
        roomNumber: _roomNumberController.text,
        roomType: _selectedRoomType,
        checkInDate: _checkInDate,
        checkOutDate: _checkOutDate,
        noOfGuests: int.tryParse(_noOfGuestsController.text) ?? 1,
        bookingStatus: _selectedBookingStatus,
        paymentMode: _selectedPaymentMode,
        paymentStatus: _selectedPaymentStatus,
        amountPaid: double.tryParse(_amountController.text) ?? 0.0,
        transactionId: _transactionController.text.isEmpty ? null : _transactionController.text,
        photoPath: _capturedPhoto?.path,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save to SQLite
      final customerId = await SQLiteService.instance.insertCustomer(customer);

      // Try to sync with Firebase if online
      final customerWithId = customer.copyWith(customerId: customerId);
      FirebaseService.instance.syncCustomerToFirebase(customerWithId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Customer added successfully!'), backgroundColor: Colors.green),
        );
        _clearForm();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _firstNameController.clear();
    _lastNameController.clear();
    _phoneController.clear();
    _emailController.clear();
    _addressController.clear();
    _pincodeController.clear();
    _idNumberController.clear();
    _roomNumberController.clear();
    _noOfGuestsController.clear();
    _amountController.clear();
    _transactionController.clear();

    setState(() {
      _selectedGender = 'Male';
      _selectedCity = 'Mumbai';
      _selectedState = 'Maharashtra';
      _selectedCountry = 'India';
      _selectedIdType = 'Aadhar';
      _selectedRoomType = 'Single';
      _selectedBookingStatus = 'Confirmed';
      _selectedPaymentMode = 'Cash';
      _selectedPaymentStatus = 'Pending';
      _selectedDob = DateTime.now().subtract(Duration(days: 18 * 365));
      _checkInDate = DateTime.now();
      _checkOutDate = DateTime.now().add(Duration(days: 1));
      _capturedPhoto = null;
      _idProofImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(languageProvider.translate('add_customer')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          TextButton.icon(
            onPressed: _clearForm,
            icon: Icon(Icons.refresh),
            label: Text('Clear'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information Section
              _buildSectionCard(
                'Basic Information',
                Icons.person_outline,
                [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _firstNameController,
                          decoration: InputDecoration(
                            labelText: languageProvider.translate('first_name'),
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _lastNameController,
                          decoration: InputDecoration(
                            labelText: languageProvider.translate('last_name'),
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedGender,
                          decoration: InputDecoration(
                            labelText: languageProvider.translate('gender'),
                            prefixIcon: Icon(Icons.wc),
                          ),
                          items: ['Male', 'Female', 'Other'].map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedGender = value!),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _selectedDob,
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now(),
                            );
                            if (date != null) {
                              setState(() => _selectedDob = date);
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Date of Birth',
                              prefixIcon: Icon(Icons.calendar_today),
                            ),
                            child: Text(
                              '${_selectedDob.day}/${_selectedDob.month}/${_selectedDob.year}',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 20),

              // Contact Details Section
              _buildSectionCard(
                'Contact Details',
                Icons.contact_phone,
                [
                  TextFormField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: languageProvider.translate('phone_number'),
                      prefixIcon: Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: languageProvider.translate('email'),
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Required';
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}'
                      ).hasMatch(value!)) {
                        return 'Invalid email';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      labelText: languageProvider.translate('address'),
                      prefixIcon: Icon(Icons.home),
                    ),
                    maxLines: 2,
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedCity,
                          decoration: InputDecoration(
                            labelText: languageProvider.translate('city'),
                            prefixIcon: Icon(Icons.location_city),
                          ),
                          items: _cities.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedCity = value!),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedState,
                          decoration: InputDecoration(
                            labelText: languageProvider.translate('state'),
                            prefixIcon: Icon(Icons.map),
                          ),
                          items: _states.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedState = value!),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedCountry,
                          decoration: InputDecoration(
                            labelText: languageProvider.translate('country'),
                            prefixIcon: Icon(Icons.public),
                          ),
                          items: _countries.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedCountry = value!),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _pincodeController,
                          decoration: InputDecoration(
                            labelText: languageProvider.translate('pincode'),
                            prefixIcon: Icon(Icons.pin_drop),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 20),

              // ID Proof Section
              _buildSectionCard(
                'Government / ID Proof',
                Icons.badge,
                [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedIdType,
                          decoration: InputDecoration(
                            labelText: 'ID Type',
                            prefixIcon: Icon(Icons.credit_card),
                          ),
                          items: _idTypes.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedIdType = value!),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _idNumberController,
                          decoration: InputDecoration(
                            labelText: 'ID Number',
                            prefixIcon: Icon(Icons.numbers),
                          ),
                          validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      children: [
                        if (_idProofImage != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _idProofImage!,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(height: 12),
                        ],
                        ElevatedButton.icon(
                          onPressed: _pickIdProof,
                          icon: Icon(Icons.upload_file),
                          label: Text(_idProofImage == null ? 'Upload ID Proof' : 'Change ID Proof'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20),

              // Booking Details Section
              _buildSectionCard(
                'Booking / Stay Details',
                Icons.hotel,
                [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _roomNumberController,
                          decoration: InputDecoration(
                            labelText: 'Room Number',
                            prefixIcon: Icon(Icons.room),
                          ),
                          validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedRoomType,
                          decoration: InputDecoration(
                            labelText: 'Room Type',
                            prefixIcon: Icon(Icons.bed),
                          ),
                          items: _roomTypes.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedRoomType = value!),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _checkInDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(Duration(days: 365)),
                            );
                            if (date != null) {
                              setState(() => _checkInDate = date);
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Check-in Date',
                              prefixIcon: Icon(Icons.calendar_today),
                            ),
                            child: Text(
                              '${_checkInDate.day}/${_checkInDate.month}/${_checkInDate.year}',
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _checkOutDate,
                              firstDate: _checkInDate,
                              lastDate: DateTime.now().add(Duration(days: 365)),
                            );
                            if (date != null) {
                              setState(() => _checkOutDate = date);
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Check-out Date',
                              prefixIcon: Icon(Icons.calendar_today),
                            ),
                            child: Text(
                              '${_checkOutDate.day}/${_checkOutDate.month}/${_checkOutDate.year}',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _noOfGuestsController,
                          decoration: InputDecoration(
                            labelText: 'Number of Guests',
                            prefixIcon: Icon(Icons.people),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value?.isEmpty ?? true) return 'Required';
                            final num = int.tryParse(value!);
                            if (num == null || num <= 0) return 'Invalid number';
                            return null;
                          },
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedBookingStatus,
                          decoration: InputDecoration(
                            labelText: 'Booking Status',
                            prefixIcon: Icon(Icons.bookmark),
                          ),
                          items: _bookingStatuses.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedBookingStatus = value!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 20),

              // Payment Information Section
              _buildSectionCard(
                'Payment Information',
                Icons.payment,
                [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedPaymentMode,
                          decoration: InputDecoration(
                            labelText: 'Payment Mode',
                            prefixIcon: Icon(Icons.payment),
                          ),
                          items: _paymentModes.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedPaymentMode = value!),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedPaymentStatus,
                          decoration: InputDecoration(
                            labelText: 'Payment Status',
                            prefixIcon: Icon(Icons.check_circle),
                          ),
                          items: _paymentStatuses.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedPaymentStatus = value!),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _amountController,
                          decoration: InputDecoration(
                            labelText: 'Amount Paid (₹)',
                            prefixIcon: Icon(Icons.currency_rupee),
                          ),
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (value?.isEmpty ?? true) return 'Required';
                            final amount = double.tryParse(value!);
                            if (amount == null || amount < 0) return 'Invalid amount';
                            return null;
                          },
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _transactionController,
                          decoration: InputDecoration(
                            labelText: 'Transaction ID (Optional)',
                            prefixIcon: Icon(Icons.receipt),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 20),

              // Photo Capture Section
              _buildSectionCard(
                'Live Photo Capture',
                Icons.camera_alt,
                [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      children: [
                        if (_capturedPhoto != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _capturedPhoto!,
                              height: 200,
                              width: 200,
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(height: 12),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _capturePhoto,
                              icon: Icon(Icons.camera_alt),
                              label: Text(_capturedPhoto == null ? 'Capture Photo' : 'Retake Photo'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                            if (_capturedPhoto != null)
                              ElevatedButton.icon(
                                onPressed: () => setState(() => _capturedPhoto = null),
                                icon: Icon(Icons.delete),
                                label: Text('Remove'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 32),

              // Save Button
              Container(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveCustomer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save),
                      SizedBox(width: 8),
                      Text(
                        languageProvider.translate('save'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[300]!),
      ),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Color(0xFF6366F1).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: Color(0xFF6366F1),
                    size: 20,
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}