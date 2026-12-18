import 'package:sqflite/sqflite.dart';
import '../contract/services.dart';
import '../models/appointment.dart';
import '../variant.dart';


class SqfliteAppointmentStore extends AppointmentStore {
  final DatabaseFactory factory;
  final String? path;

  Database? _database;

  SqfliteAppointmentStore({
    DatabaseFactory? factory,
    String? path,
  })  : factory = factory ?? databaseFactory,
        path = path;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = path ?? '${await getDatabasesPath()}/medibook.db';

    _database = await factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE appointments (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              doctorId INTEGER NOT NULL,
              doctorName TEXT NOT NULL,
              patientName TEXT NOT NULL,
              phone TEXT NOT NULL,
              date TEXT NOT NULL,
              time TEXT NOT NULL,
              userEmail TEXT NOT NULL
            )
          ''');
        },
      ),
    );

    return _database!;
  }

  @override
  Future<int> insert (Appointment appointment) async {
    final db = await database;

    final map = appointment.toMap();
    map.remove('id');

    return db.insert('appointments', map);

  }

  /// All bookings, sorted by date then time in YOUR VARIANT's order.
  @override
  Future<List<Appointment>> getAll() async{
    final db = await database;

    final rows = await db.query(
      'appointments',
      orderBy: sortNewestFirst
          ? 'date DESC, time DESC'
          : 'date ASC, time ASC',
    );

    return rows.map((row) => Appointment.fromMap(row)).toList();
  }

  @override
  Future<void> delete(int id) async{
    final db = await database;

    await db.delete(
      'appointments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> close() async{
    await _database?.close();
    _database = null;
  }
}
