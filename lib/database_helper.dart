  import 'package:act11/main.dart';
import 'package:path/path.dart';
	import 'package:sqflite/sqflite.dart';
	import 'package:path_provider/path_provider.dart';
	

	class DatabaseHelper {
	  static const _databaseName = "MyDatabase.db";
	  static const _databaseVersion = 1;
	

	  static const table = 'folder';
    static const columnId = 'id';
    static const columnName = 'name';
    static const columnPreviewImage = 'previewImage';
    static const columnCreatedAt = 'createdAt';


    static const table2 = 'card';
    static const columnImageUrl = 'imageUrl';
    static const columnSuit = 'suit';
    static const columnImageBytes = 'imageBytes';
    static const columnFolderId = 'folderId';
              
	

	  late Database _db;
	

	  // this opens the database (and creates it if it doesn't exist)
	  Future<void> init() async {
	    final documentsDirectory = await getApplicationDocumentsDirectory();
	    final path = join(documentsDirectory.path, _databaseName);
	    _db = await openDatabase(
	      path,
	      version: _databaseVersion,
	      onCreate: _onCreate,
	    );
	  }
	

	  // SQL code to create the database table
	  Future _onCreate(Database db, int version) async {
	    await db.execute('''
	          CREATE TABLE $table (
	            $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
	            $columnName TEXT NOT NULL,
	            $columnPreviewImage TEXT NOT NULL,
              $columnCreatedAt TEXT NOT NULL
	          )            
	          ''');
      await db.execute('''
            CREATE TABLE $table2 (
              $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
              $columnName TEXT NOT NULL,
              $columnSuit TEXT NOT NULL,
              $columnImageUrl TEXT NOT NULL,
              $columnImageBytes TEXT,
              $columnFolderId INTEGER FOREIGN KEY,
              $columnCreatedAt TEXT NOT NULL,
              FOREIGN KEY ($columnFolderId) REFERENCES $table($columnId) ON DELETE SET NULL
            )
            ''');
	  }
	

	  // Helper methods
	

	  // Inserts a row in the database where each key in the Map is a column name
	  // and the value is the column value. The return value is the id of the
	  // inserted row.
	  Future<int> insert(Map<String, dynamic> row) async {
	    return await _db.insert(table, row);
	  }
	

	  // All of the rows are returned as a list of maps, where each map is
	  // a key-value list of columns.
	  Future<List<Map<String, dynamic>>> queryAllRows() async {
	    return await _db.query(table);
	  }
	

	  // All of the methods (insert, query, update, delete) can also be done using
	  // raw SQL commands. This method uses a raw query to give the row count.
	  Future<int> queryRowCount() async {
	    final results = await _db.rawQuery('SELECT COUNT(*) FROM $table');
	    return Sqflite.firstIntValue(results) ?? 0;
	  }
	

	  // We are assuming here that the id column in the map is set. The other
	  // column values will be used to update the row.
	  Future<int> update(Map<String, dynamic> row) async {
	    int id = row[columnId];
	    return await _db.update(
	      table,
	      row,
	      where: '$columnId = ?',
	      whereArgs: [id],
	    );
	  }
	

	  // Deletes the row specified by the id. The number of affected rows is
	  // returned. This should be 1 as long as the row exists.
	  Future<int> delete(int id) async {
	    return await _db.delete(
	      table,
	      where: '$columnId = ?',
	      whereArgs: [id],
	    );
	  }
	}

class Folder {
  int? id;
  String name;
  String? previewImage;
  DateTime createdAt;

  Folder({this.id, required this.name, this.previewImage, required this.createdAt});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'previewImage': previewImage,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Folder.fromMap(Map<String, dynamic> map) {
    return Folder(
      id: map['id'],
      name: map['name'],
      previewImage: map['previewImage'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}


class Card {
  int? id;
  String name;
  String suit;
  String imageUrl;
  String? imageBytes; // base64 string
  int? folderId;
  DateTime createdAt;

  Card({
    this.id,
    required this.name,
    required this.suit,
    required this.imageUrl,
    this.imageBytes,
    this.folderId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'suit': suit,
      'imageUrl': imageUrl,
      'imageBytes': imageBytes,
      'folderId': folderId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Card.fromMap(Map<String, dynamic> map) {
    return Card(
      id: map['id'],
      name: map['name'],
      suit: map['suit'],
      imageUrl: map['imageUrl'],
      imageBytes: map['imageBytes'],
      folderId: map['folderId'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

class FolderRepository {
  /// Fetch all folders (newest first)
  Future<List<Folder>> getAllFolders() async {
    final db = await dbHelper._db;
    final result = await db.query('folders', orderBy: 'createdAt DESC');
    return result.map((map) => Folder.fromMap(map)).toList();
  }

  /// Fetch a single folder by ID
  Future<Folder?> getFolder(int id) async {
    final db = await dbHelper._db;
    final result = await db.query('folders', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? Folder.fromMap(result.first) : null;
  }

  /// Insert a new folder
  Future<int> insertFolder(Folder folder) async {
    final db = await dbHelper._db;
    return await db.insert('folders', folder.toMap());
  }

  /// Update an existing folder
  Future<int> updateFolder(Folder folder) async {
    final db = await dbHelper._db;
    return await db.update(
      'folders',
      folder.toMap(),
      where: 'id = ?',
      whereArgs: [folder.id],
    );
  }

  /// Delete a folder by ID
  Future<int> deleteFolder(int id) async {
    final db = await dbHelper._db;
    return await db.delete('folders', where: 'id = ?', whereArgs: [id]);
  }
}

class CardRepository {
  /// Fetch all cards (newest first)
  Future<List<Card>> getAllCards() async {
    final db = await dbHelper._db;
    final result = await db.query('cards', orderBy: 'createdAt DESC');
    return result.map((map) => Card.fromMap(map)).toList();
  }

  /// Fetch cards assigned to a specific folder
  Future<List<Card>> getCardsByFolder(int folderId) async {
    final db = await dbHelper._db;
    final result = await db.query(
      'cards',
      where: 'folderId = ?',
      whereArgs: [folderId],
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => Card.fromMap(map)).toList();
  }

  /// Fetch cards not assigned to any folder
  Future<List<Card>> getUnassignedCards() async {
    final db = await dbHelper._db;
    final result = await db.query(
      'cards',
      where: 'folderId IS NULL',
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => Card.fromMap(map)).toList();
  }

  /// Insert a new card
  Future<int> insertCard(Card card) async {
    final db = await dbHelper._db;
    return await db.insert('cards', card.toMap());
  }

  /// Update an existing card
  Future<int> updateCard(Card card) async {
    final db = await dbHelper._db;
    return await db.update(
      'cards',
      card.toMap(),
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  /// Delete a card by ID
  Future<int> deleteCard(int id) async {
    final db = await dbHelper._db;
    return await db.delete('cards', where: 'id = ?', whereArgs: [id]);
  }
}

