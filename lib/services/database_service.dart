import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('mpepe.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path, 
      version: 2, 
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const doubleType = 'REAL NOT NULL';
    const intType = 'INTEGER NOT NULL';
    final textTypeNull = 'TEXT';

    await db.execute('''
CREATE TABLE transactions (
  id $idType,
  amount $doubleType,
  recipient $textType,
  date $textType,
  type $intType,
  originalMessage $textType,
  category $textType,
  note $textTypeNull
)
    ''');

    await db.execute('''
CREATE TABLE contacts (
  id $idType, 
  name $textType,
  notes $textTypeNull
)
    ''');

    await db.execute('''
CREATE TABLE groups (
  id $idType,
  name $textType,
  budget $doubleType,
  description $textTypeNull
)
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
     if (oldVersion < 2) {
       await db.execute('''
CREATE TABLE contacts (
  id TEXT PRIMARY KEY, 
  name TEXT NOT NULL,
  notes TEXT
)
       ''');
       
       await db.execute('''
CREATE TABLE groups (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  budget REAL NOT NULL,
  description TEXT
)
       ''');
     }
  }

  // --- Transactions ---

  Future<void> insertTransaction(MpepeTransaction transaction) async {
    final db = await instance.database;
    await db.insert(
      'transactions', 
      transaction.toMap(), 
      conflictAlgorithm: ConflictAlgorithm.ignore
    );
    // Also auto-add contact if not exists
    await insertContact(transaction.recipient, transaction.recipient); 
  }

  Future<void> batchInsert(List<MpepeTransaction> transactions) async {
    final db = await instance.database;
    final batch = db.batch();
    for (var tx in transactions) {
      batch.insert(
        'transactions', 
        tx.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore
      );
      // We can't batch insert contacts efficiently here easily without checking existence, 
      // but we will do a lazy strategy: fetching transactions effectively performs a join or we update UI.
    }
    await batch.commit(noResult: true);
  }

  Future<List<MpepeTransaction>> getAllTransactions() async {
    final db = await instance.database;
    final orderBy = 'date DESC';
    // We could do a JOIN here to get custom contact names
    // SELECT t.*, c.name as contactName FROM transactions t LEFT JOIN contacts c ON t.recipient = c.id
    
    final result = await db.rawQuery('''
      SELECT t.*, c.name as contactName 
      FROM transactions t 
      LEFT JOIN contacts c ON t.recipient = c.id
      ORDER BY $orderBy
    ''');

    return result.map((json) {
       // Helper to inject contact name if exists
       var map = Map<String, dynamic>.from(json);
       if (map['contactName'] != null && map['contactName'] != map['recipient']) {
         // Modify recipient to show custom name? 
         // Or we can add a transient field in model. 
         // For now, let's just swap recipient for display if the user set a custom name.
         // Actually, let's keep recipient as identifier and use a new model field if possible, 
         // but strictly for this app, replacing 'recipient' with 'contactName' in the UI model is a dirty but effective display hack.
         // Let's rely on the Model to hold it if valid.
         map['recipient'] = map['contactName']; 
       }
       return MpepeTransaction.fromMap(map);
    }).toList();
  }

  Future<void> updateTransaction(MpepeTransaction transaction) async {
    final db = await instance.database;
    await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }
  
  // --- Contacts ---
  
  Future<void> insertContact(String id, String name, {String? notes}) async {
    final db = await instance.database;
    // Check if exists
    final exists = await db.query('contacts', where: 'id = ?', whereArgs: [id]);
    if (exists.isEmpty) {
      await db.insert('contacts', {'id': id, 'name': name, 'notes': notes});
    }
  }

  Future<void> updateContact(String id, String newName) async {
     final db = await instance.database;
     // simple upsert logic
     final count = await db.update('contacts', {'name': newName}, where: 'id = ?', whereArgs: [id]);
     if (count == 0) {
       await db.insert('contacts', {'id': id, 'name': newName});
     }
  }
  
  Future<List<Map<String, dynamic>>> getAllGroups() async {
    final db = await instance.database;
    return await db.query('groups');
  }

  Future<void> createGroup(String id, String name, double budget) async {
    final db = await instance.database;
    await db.insert('groups', {'id': id, 'name': name, 'budget': budget});
  }

  Future<void> deleteAll() async {
    final db = await instance.database;
    await db.delete('transactions');
    await db.delete('contacts');
    await db.delete('groups');
  }
}
