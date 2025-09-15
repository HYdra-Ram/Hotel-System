// lib/services/sqlite_service.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/customer.dart';

class SQLiteService {
  static final SQLiteService _instance = SQLiteService._internal();
  static SQLiteService get instance => _instance;
  SQLiteService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'hotel_management.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE customers (
        customer_id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        gender TEXT NOT NULL,
        date_of_birth INTEGER NOT NULL,
        age INTEGER NOT NULL,
        phone_number TEXT NOT NULL,
        email TEXT NOT NULL,
        address TEXT NOT NULL,
        city TEXT NOT NULL,
        state TEXT NOT NULL,
        country TEXT NOT NULL,
        pincode TEXT NOT NULL,
        id_type TEXT NOT NULL,
        id_number TEXT NOT NULL,
        id_proof_image_path TEXT,
        room_number TEXT NOT NULL,
        room_type TEXT NOT NULL,
        check_in_date INTEGER NOT NULL,
        check_out_date INTEGER NOT NULL,
        no_of_guests INTEGER NOT NULL,
        booking_status TEXT NOT NULL,
        payment_mode TEXT NOT NULL,
        payment_status TEXT NOT NULL,
        amount_paid REAL NOT NULL,
        transaction_id TEXT,
        photo_path TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    // Insert default admin user
    await db.insert('users', {
      'email': 'admin@hotel.com',
      'password': 'admin123',
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<int> insertCustomer(Customer customer) async {
    final db = await database;
    return await db.insert('customers', customer.toJson());
  }

  Future<List<Customer>> getAllCustomers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'customers',
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => Customer.fromJson(maps[i]));
  }

  Future<Customer?> getCustomer(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'customers',
      where: 'customer_id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Customer.fromJson(maps.first);
  }

  Future<List<Customer>> searchCustomers(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'customers',
      where: '''
        first_name LIKE ? OR 
        last_name LIKE ? OR 
        email LIKE ? OR 
        phone_number LIKE ? OR
        room_number LIKE ?
      ''',
      whereArgs: ['%$query%', '%$query%', '%$query%', '%$query%', '%$query%'],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => Customer.fromJson(maps[i]));
  }

  Future<int> updateCustomer(Customer customer) async {
    final db = await database;
    return await db.update(
      'customers',
      customer.toJson(),
      where: 'customer_id = ?',
      whereArgs: [customer.customerId],
    );
  }

  Future<int> deleteCustomer(int id) async {
    final db = await database;
    return await db.delete(
      'customers',
      where: 'customer_id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> authenticateUser(String email, String password) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    return result.isNotEmpty;
  }

// Replace the getDashboardStats method with this corrected version:
  Future<Map<String, int>> getDashboardStats() async {
    final db = await database;

    final totalCustomersResult = await db.rawQuery('SELECT COUNT(*) FROM customers');
    final totalCustomers = totalCustomersResult.first.values.first as int;

    final checkedInResult = await db.rawQuery("SELECT COUNT(*) FROM customers WHERE booking_status = 'Checked-In'");
    final checkedIn = checkedInResult.first.values.first as int;

    final checkedOutResult = await db.rawQuery("SELECT COUNT(*) FROM customers WHERE booking_status = 'Checked-Out'");
    final checkedOut = checkedOutResult.first.values.first as int;

    final confirmedResult = await db.rawQuery("SELECT COUNT(*) FROM customers WHERE booking_status = 'Confirmed'");
    final confirmed = confirmedResult.first.values.first as int;

    return {
      'total': totalCustomers,
      'checkedIn': checkedIn,
      'checkedOut': checkedOut,
      'confirmed': confirmed,
    };
  }

  Future<double> getTotalRevenue() async {
    final db = await database;
    final result = await db.rawQuery(
      "SELECT SUM(amount_paid) as total FROM customers WHERE payment_status = 'Paid'",
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
}
