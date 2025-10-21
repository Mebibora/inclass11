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

