import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:io';
import '../models/customer.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  static FirebaseService get instance => _instance;
  FirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<bool> isOnline() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  Future<UserCredential?> signInWithEmailAndPassword(
      String email,
      String password
      ) async {
    try {
      if (!await isOnline()) return null;

      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      print('Firebase sign in error: $e');
      return null;
    }
  }

  Future<bool> syncCustomerToFirebase(Customer customer) async {
    try {
      if (!await isOnline()) return false;

      String customerId = customer.customerId?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString();

      await _database
          .child('customers')
          .child(customerId)
          .set(customer.toJson());

      return true;
    } catch (e) {
      print('Firebase sync error: $e');
      return false;
    }
  }

  Future<String?> uploadImage(File imageFile, String path) async {
    try {
      if (!await isOnline()) return null;

      final ref = _storage.ref().child(path);
      final uploadTask = await ref.putFile(imageFile);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      print('Firebase upload error: $e');
      return null;
    }
  }

  Future<List<Customer>> getCustomersFromFirebase() async {
    try {
      if (!await isOnline()) return [];

      final snapshot = await _database.child('customers').get();
      if (!snapshot.exists) return [];

      final data = snapshot.value as Map<dynamic, dynamic>;
      return data.values
          .map((json) => Customer.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e) {
      print('Firebase get customers error: $e');
      return [];
    }
  }

  Future<bool> deleteCustomerFromFirebase(int customerId) async {
    try {
      if (!await isOnline()) return false;

      await _database
          .child('customers')
          .child(customerId.toString())
          .remove();

      return true;
    } catch (e) {
      print('Firebase delete error: $e');
      return false;
    }
  }

  User? getCurrentUser() {
    return _auth.currentUser;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
