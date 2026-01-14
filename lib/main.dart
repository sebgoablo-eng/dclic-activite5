import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

void main() {
  runApp(const MonApplication());
}

/* =========================================================
   CLASSE PRINCIPALE DE L’APPLICATION
========================================================= */
class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RedacteurInterface(),
    );
  }
}

/* =========================================================
   MODÈLE : CLASSE REDACTEUR
========================================================= */
class Redacteur {
  int? id;
  String nom;
  String prenom;
  String email;

  Redacteur({
    this.id,
    required this.nom,
    required this.prenom,
    required this.email,
  });

  Redacteur.sansId({
    required this.nom,
    required this.prenom,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'nom': nom, 'prenom': prenom, 'email': email};
  }
}

/* =========================================================
   GESTION DE LA BASE DE DONNÉES (SQLite)
========================================================= */
class DatabaseManager {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final path = p.join(await getDatabasesPath(), 'redacteurs.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE redacteurs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT,
            prenom TEXT,
            email TEXT
          )
        ''');
      },
    );
  }

  static Future<void> insertRedacteur(Redacteur r) async {
    final db = await database;
    await db.insert('redacteurs', r.toMap());
  }

  static Future<List<Redacteur>> getAllRedacteurs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('redacteurs');

    return List.generate(maps.length, (i) {
      return Redacteur(
        id: maps[i]['id'],
        nom: maps[i]['nom'],
        prenom: maps[i]['prenom'],
        email: maps[i]['email'],
      );
    });
  }

  static Future<void> updateRedacteur(Redacteur r) async {
    final db = await database;
    await db.update(
      'redacteurs',
      r.toMap(),
      where: 'id = ?',
      whereArgs: [r.id],
    );
  }

  static Future<void> deleteRedacteur(int id) async {
    final db = await database;
    await db.delete('redacteurs', where: 'id = ?', whereArgs: [id]);
  }
}

/* =========================================================
   INTERFACE UTILISATEUR (STATEFUL)
========================================================= */
class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  List<Redacteur> redacteurs = [];

  @override
  void initState() {
    super.initState();
    _chargerRedacteurs();
  }

  void _chargerRedacteurs() async {
    final data = await DatabaseManager.getAllRedacteurs();
    setState(() {
      redacteurs = data;
    });
  }

  void _ajouterRedacteur() async {
    if (_nomController.text.isEmpty ||
        _prenomController.text.isEmpty ||
        _emailController.text.isEmpty) {
      return;
    }

    final r = Redacteur.sansId(
      nom: _nomController.text,
      prenom: _prenomController.text,
      email: _emailController.text,
    );

    await DatabaseManager.insertRedacteur(r);

    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();

    _chargerRedacteurs();
  }

  void _modifierRedacteur(Redacteur r) {
    final nomCtrl = TextEditingController(text: r.nom);
    final prenomCtrl = TextEditingController(text: r.prenom);
    final emailCtrl = TextEditingController(text: r.email);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le rédacteur'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomCtrl,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: prenomCtrl,
              decoration: const InputDecoration(labelText: 'Prénom'),
            ),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await DatabaseManager.updateRedacteur(
                Redacteur(
                  id: r.id,
                  nom: nomCtrl.text,
                  prenom: prenomCtrl.text,
                  email: emailCtrl.text,
                ),
              );
              Navigator.pop(context);
              _chargerRedacteurs();
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _supprimerRedacteur(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmation'),
        content: const Text('Voulez-vous supprimer ce rédacteur ?'),
        actions: [
          TextButton(
            onPressed: () async {
              await DatabaseManager.deleteRedacteur(id);
              Navigator.pop(context);
              _chargerRedacteurs();
            },
            child: const Text('Oui'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Non'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gestion des rédacteurs',
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
        backgroundColor: Colors.pinkAccent,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search, color: Colors.white),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: _prenomController,
              decoration: const InputDecoration(labelText: 'Prénom'),
            ),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
              ),
              onPressed: _ajouterRedacteur,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Ajouter un rédacteur',
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: redacteurs.length,
                itemBuilder: (context, index) {
                  final r = redacteurs[index];
                  return Card(
                    child: ListTile(
                      title: Text('${r.nom} ${r.prenom}'),
                      subtitle: Text(r.email),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _modifierRedacteur(r),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _supprimerRedacteur(r.id!),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
