class Customer {
  final int? customerId;
  final String firstName;
  final String lastName;
  final String gender;
  final DateTime dateOfBirth;
  final int age;
  final String phoneNumber;
  final String email;
  final String address;
  final String city;
  final String state;
  final String country;
  final String pincode;
  final String idType;
  final String idNumber;
  final String? idProofImagePath;
  final String roomNumber;
  final String roomType;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int noOfGuests;
  final String bookingStatus;
  final String paymentMode;
  final String paymentStatus;
  final double amountPaid;
  final String? transactionId;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  Customer({
    this.customerId,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.dateOfBirth,
    required this.age,
    required this.phoneNumber,
    required this.email,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
    required this.idType,
    required this.idNumber,
    this.idProofImagePath,
    required this.roomNumber,
    required this.roomType,
    required this.checkInDate,
    required this.checkOutDate,
    required this.noOfGuests,
    required this.bookingStatus,
    required this.paymentMode,
    required this.paymentStatus,
    required this.amountPaid,
    this.transactionId,
    this.photoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'first_name': firstName,
      'last_name': lastName,
      'gender': gender,
      'date_of_birth': dateOfBirth.millisecondsSinceEpoch,
      'age': age,
      'phone_number': phoneNumber,
      'email': email,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'pincode': pincode,
      'id_type': idType,
      'id_number': idNumber,
      'id_proof_image_path': idProofImagePath,
      'room_number': roomNumber,
      'room_type': roomType,
      'check_in_date': checkInDate.millisecondsSinceEpoch,
      'check_out_date': checkOutDate.millisecondsSinceEpoch,
      'no_of_guests': noOfGuests,
      'booking_status': bookingStatus,
      'payment_mode': paymentMode,
      'payment_status': paymentStatus,
      'amount_paid': amountPaid,
      'transaction_id': transactionId,
      'photo_path': photoPath,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': customerId?.toString() ?? '',
      'name': '$firstName $lastName',
      'email': email,
      'phone': phoneNumber,
      'address': address,
      'company': roomType, // Using room type as company
      'notes': 'Room: $roomNumber, Status: $bookingStatus',
      'type': 'Regular',
      'isActive': bookingStatus != 'Checked-Out' && bookingStatus != 'Cancelled',
      'lastUpdated': updatedAt.toIso8601String(),
    };
  }

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      customerId: json['customer_id'] is int ? json['customer_id'] : int.tryParse(json['customer_id']?.toString() ?? '0'),
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      gender: json['gender'] ?? '',
      dateOfBirth: DateTime.fromMillisecondsSinceEpoch(json['date_of_birth'] ?? 0),
      age: json['age'] is int ? json['age'] : int.tryParse(json['age']?.toString() ?? '0') ?? 0,
      phoneNumber: json['phone_number'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      pincode: json['pincode'] ?? '',
      idType: json['id_type'] ?? '',
      idNumber: json['id_number'] ?? '',
      idProofImagePath: json['id_proof_image_path'],
      roomNumber: json['room_number'] ?? '',
      roomType: json['room_type'] ?? '',
      checkInDate: DateTime.fromMillisecondsSinceEpoch(json['check_in_date'] ?? 0),
      checkOutDate: DateTime.fromMillisecondsSinceEpoch(json['check_out_date'] ?? 0),
      noOfGuests: json['no_of_guests'] is int ? json['no_of_guests'] : int.tryParse(json['no_of_guests']?.toString() ?? '1') ?? 1,
      bookingStatus: json['booking_status'] ?? '',
      paymentMode: json['payment_mode'] ?? '',
      paymentStatus: json['payment_status'] ?? '',
      amountPaid: (json['amount_paid'] is double ? json['amount_paid'] : double.tryParse(json['amount_paid']?.toString() ?? '0')) ?? 0.0,
      transactionId: json['transaction_id'],
      photoPath: json['photo_path'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['created_at'] ?? DateTime.now().millisecondsSinceEpoch),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updated_at'] ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  Customer copyWith({
    int? customerId,
    String? firstName,
    String? lastName,
    String? gender,
    DateTime? dateOfBirth,
    int? age,
    String? phoneNumber,
    String? email,
    String? address,
    String? city,
    String? state,
    String? country,
    String? pincode,
    String? idType,
    String? idNumber,
    String? idProofImagePath,
    String? roomNumber,
    String? roomType,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    int? noOfGuests,
    String? bookingStatus,
    String? paymentMode,
    String? paymentStatus,
    double? amountPaid,
    String? transactionId,
    String? photoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Customer(
      customerId: customerId ?? this.customerId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      age: age ?? this.age,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      pincode: pincode ?? this.pincode,
      idType: idType ?? this.idType,
      idNumber: idNumber ?? this.idNumber,
      idProofImagePath: idProofImagePath ?? this.idProofImagePath,
      roomNumber: roomNumber ?? this.roomNumber,
      roomType: roomType ?? this.roomType,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      noOfGuests: noOfGuests ?? this.noOfGuests,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      paymentMode: paymentMode ?? this.paymentMode,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      amountPaid: amountPaid ?? this.amountPaid,
      transactionId: transactionId ?? this.transactionId,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}