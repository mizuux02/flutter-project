import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Singleton pattern (makes sure we only have ONE database connection)
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // 1. OPEN DATABASE
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'event_booking.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // 2. CREATE TABLES
  Future<void> _onCreate(Database db, int version) async {
    // A. Users Table
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE,
        password TEXT,
        name TEXT,
        phone TEXT,
        role TEXT
      )
    ''');

    // B. Menu Table
    await db.execute('''
      CREATE TABLE menu(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        price TEXT,
        description TEXT,
        imagePath TEXT
      )
    ''');

    // C. Bookings Table (With bookingTime!)
    await db.execute('''
      CREATE TABLE bookings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER,
        customerName TEXT,
        packageTitle TEXT,
        date TEXT,
        guestCount INTEGER,
        totalPrice TEXT,
        status TEXT,
        bookingTime TEXT
      )
    ''');

    // D. Insert Default Admin User immediately
    await db.insert('users', {
      'email': 'admin',
      'password': 'admin',
      'name': 'Super Admin',
      'phone': '000-0000',
      'role': 'admin'
    });

    // E. Insert Default Menu Items
    await db.insert('menu', {
      'title': 'Premium Steak Dinner',
      'price': 'RM50',
      'description': 'Premium Wagyu beef with sides.',
      'imagePath': 'assets/images/steak.jpg'
    });

    await db.insert('menu', {
      'title': 'Ocean Delight',
      'price': 'RM45',
      'description': 'Fresh lobster and seafood platter.',
      'imagePath': 'assets/images/seafood.jpg'
    });

    print("DATABASE CREATED & SEEDED!");
  }

  // --- HELPER FUNCTIONS (These were missing!) ---

  // Register a new user
  Future<int> registerUser(Map<String, dynamic> user) async {
    Database db = await database;
    return await db.insert('users', user);
  }

  // Login Check
  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    Database db = await database;
    List<Map<String, dynamic>> results = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (results.isNotEmpty) {
      return results.first;
    }
    return null; // Login failed
  }

  // Get all Menu Items
  Future<List<Map<String, dynamic>>> getMenuPackages() async {
    Database db = await database;
    return await db.query('menu');
  }

  // Add a Booking (THIS FIXED YOUR ERROR)
  Future<int> createBooking(Map<String, dynamic> booking) async {
    Database db = await database;
    return await db.insert('bookings', booking);
  }

  // Get User's Bookings
  Future<List<Map<String, dynamic>>> getUserBookings(int userId) async {
    Database db = await database;
    return await db.query('bookings', where: 'userId = ?', whereArgs: [userId]);
  }

  // Get ALL Bookings (For Admin)
  Future<List<Map<String, dynamic>>> getAllBookings() async {
    Database db = await database;
    // Order by newest first
    return await db.query('bookings', orderBy: "id DESC");
  }
  // --- NEW FUNCTIONS FOR ADMIN ---

  // 1. Get ALL Users (For Admin User List)
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    Database db = await database;
    return await db.query('users');
  }

  // 2. Delete a Menu Item
  Future<int> deleteMenuPackage(int id) async {
    Database db = await database;
    return await db.delete('menu', where: 'id = ?', whereArgs: [id]);
  }

  // 3. Delete a User (Optional, if you want to ban people)
  Future<int> deleteUser(int id) async {
    Database db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }
  // --- NEW: Edit & Cancel Functions ---

  // 1. Delete a Booking (Cancel)
  Future<int> deleteBooking(int id) async {
    Database db = await database;
    return await db.delete('bookings', where: 'id = ?', whereArgs: [id]);
  }

  // 2. Update a Booking (Edit)
  Future<int> updateBooking(Map<String, dynamic> booking) async {
    Database db = await database;
    return await db.update(
      'bookings',
      booking,
      where: 'id = ?',
      whereArgs: [booking['id']], // Ensure we update the correct row!
    );
  }
  // 4. Update Menu Package
  Future<int> updateMenuPackage(Map<String, dynamic> item) async {
    Database db = await database;
    return await db.update(
      'menu',
      item,
      where: 'id = ?',
      whereArgs: [item['id']],
    );
  }
}