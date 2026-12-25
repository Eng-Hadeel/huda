import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/app_user.dart';
import '../models/product.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  /// Passwords are never stored as plain text: we keep a SHA-256 hash of
  /// "email:password" (the email works as a salt).
  static String hashPassword(String email, String password) {
    final input = '${email.trim().toLowerCase()}:$password';
    return sha256.convert(utf8.encode(input)).toString();
  }

  /// Version 2: replace the plain-text passwords of existing users with hashes.
  Future<void> _upgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      final users = await db.query('users', columns: ['id', 'email', 'password']);
      for (final u in users) {
        await db.update(
          'users',
          {'password': hashPassword(u['email'] as String, u['password'] as String)},
          where: 'id = ?',
          whereArgs: [u['id']],
        );
      }
    }
  }

  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), 'huda_beauty.db');
    _db = await openDatabase(path, version: 2, onUpgrade: _upgrade, onCreate: (db, version) async {
      await db.execute('''CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL, email TEXT UNIQUE NOT NULL, password TEXT NOT NULL, role TEXT NOT NULL)''');
      await db.execute('''CREATE TABLE products(id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL, description TEXT NOT NULL, price REAL NOT NULL,
        image TEXT NOT NULL, category TEXT NOT NULL, stock INTEGER NOT NULL)''');
      await db.execute('''CREATE TABLE orders(id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL, customerName TEXT NOT NULL, phone TEXT NOT NULL,
        address TEXT NOT NULL, total REAL NOT NULL, createdAt TEXT NOT NULL)''');
      await db.execute('''CREATE TABLE order_items(id INTEGER PRIMARY KEY AUTOINCREMENT,
        orderId INTEGER NOT NULL, productName TEXT NOT NULL, quantity INTEGER NOT NULL,
        unitPrice REAL NOT NULL)''');
      await db.insert('users', {'name':'Administrator','email':'admin@huda.com',
        'password':hashPassword('admin@huda.com', 'admin123'),'role':'admin'});
      final products = [
        Product(name:'Faux Filler Extra Shine Lip Gloss', description:'Gloss يمنح الشفاه لمعاناً وترطيباً.', price:32, image:'prodactLipgloss.png', category:'Lips'),
        Product(name:'Empowered Eyeshadow Palette', description:'لوحة ظلال عيون بألوان غنية.', price:65, image:'shadows.png', category:'Eyes'),
        Product(name:'Easy Bake Loose Powder', description:'بودرة تثبيت بلمسة ناعمة.', price:48, image:'prodactBwder.png', category:'Face'),
        Product(name:'Blush Filter Cream Blush', description:'بلاشر كريمي بلون طبيعي.', price:39, image:'prodctBlash.png', category:'Face'),
        Product(name:'Coat Wow! Mascara', description:'ماسكارا لكثافة وحجم الرموش.', price:42, image:'prodctMscara.png', category:'Eyes'),
        Product(name:'Easy Bake Setting Spray', description:'بخاخ لتثبيت المكياج.', price:45, image:'prodctSattingSpry.png', category:'Face'),
        Product(name:'Easy Blur Foundation', description:'فاونديشن بتغطية ناعمة.', price:55, image:'foundeshin.png', category:'Face'),
        Product(name:'Lip Contour 2.0 Pencil', description:'قلم تحديد شفاه سهل الاستخدام.', price:28, image:'lipliner.png', category:'Lips'),
        Product(name:'BombBrows Microshade Pencil', description:'قلم لتحديد الحواجب بدقة.', price:26, image:'eyebrows.png', category:'Eyes'),
        Product(name:'Huda Beauty Fragrance', description:'عطر أنيق من مجموعة هدى بيوتي.', price:75, image:'perfum.jpg', category:'Fragrance'),
      ];
      for (final p in products) { await db.insert('products', p.toMap()); }
    });
    return _db!;
  }

  Future<AppUser?> login(String email, String password) async {
    final db = await database;
    final rows = await db.query('users', where:'email = ? AND password = ?', whereArgs:[email.trim(), hashPassword(email, password)]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      final db = await database;
      await db.insert('users', {'name':name.trim(), 'email':email.trim(), 'password':hashPassword(email, password), 'role':'customer'});
      return true;
    } on DatabaseException { return false; }
  }

  Future<List<Product>> getProducts() async {
    final db = await database;
    final rows = await db.query('products', orderBy:'id DESC');
    return rows.map(Product.fromMap).toList();
  }

  Future<void> placeOrder({required AppUser user, required String phone,
    required String address, required double total, required List<Map<String,Object?>> items}) async {
    final db = await database;
    await db.transaction((txn) async {
      // Reduce the stock first; if any product is not available the whole order is cancelled.
      for (final item in items) {
        final updated = await txn.rawUpdate(
          'UPDATE products SET stock = stock - ? WHERE name = ? AND stock >= ?',
          [item['quantity'], item['productName'], item['quantity']],
        );
        if (updated == 0) {
          throw StateError('Not enough stock for ${item['productName']}');
        }
      }
      final orderId = await txn.insert('orders', {'userId':user.id, 'customerName':user.name,
        'phone':phone, 'address':address, 'total':total, 'createdAt':DateTime.now().toIso8601String()});
      for (final item in items) {
        await txn.insert('order_items', {'orderId':orderId, ...item});
      }
    });
  }

Future<List<AppUser>> getCustomers() async {
  final db = await database;
  final rows = await db.query(
    'users',
    where: "role = ?",
    whereArgs: ['customer'],
    orderBy: 'id DESC',
  );
  return rows.map((e) => AppUser.fromMap(e)).toList();
}

Future<List<Map<String, Object?>>> getOrders() async {
  final db = await database;
  return await db.query('orders', orderBy: 'id DESC');
}

Future<double> totalSales() async {
  final db = await database;
  final result = await db.rawQuery(
    'SELECT SUM(total) AS total FROM orders',
  );
  return (result.first['total'] as num?)?.toDouble() ?? 0;
}

Future<List<Map<String, Object?>>> getOrderItems(int orderId) async {
  final db = await database;

  return await db.rawQuery('''
    SELECT order_items.*, products.image
    FROM order_items
    LEFT JOIN products
    ON order_items.productName = products.name
    WHERE order_items.orderId = ?
  ''', [orderId]);
}

Future<int> addProduct(Product product) async {
  final db = await database;
  return await db.insert('products', product.toMap());
}

Future<int> updateProduct(Product product) async {
  final db = await database;
  return await db.update(
    'products',
    product.toMap()..remove('id'),
    where: 'id = ?',
    whereArgs: [product.id],
  );
}

Future<int> deleteProduct(int id) async {
  final db = await database;
  return await db.delete(
    'products',
    where: 'id = ?',
    whereArgs: [id],
  );
}

}
