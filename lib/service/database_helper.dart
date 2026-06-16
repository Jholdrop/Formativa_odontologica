import 'package:path/path.dart';
import 'package:sa_formativa_odontologico_sqlite/model/atendimento_model.dart';
import 'package:sa_formativa_odontologico_sqlite/model/paciente_model.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  //classe do tipo singleton (permite o instanciamento de um unico obj por vez)
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), "odontologico_db");
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE pacientes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nomeCompleto TEXT,
          cpf TEXT,
          dataNascimento TEXT,
          telefone TEXT,
          email TEXT,
          historicoMedico TEXT)''');
        await db.execute(
          '''CREATE TABLE atendimentos(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          pacienteId INTEGER,
          data TEXT,
          hora TEXT,
          descricaoProcedimento TEXT,
          dentesEnvolvidos TEXT,
          observacoes TEXT,
          valorCobrado REAL,
          FOREIGN KEY(pacienteId) REFERENCES pacientes(id) ON DELETE CASCADE)''',
        );
      },
      onConfigure: (db) async => await db.execute("PRAGMA foreign_keys = ON"),
    );
  }

  //metodos do CRUD Simplificados

  //inserir paciente
  Future<int> insertPaciente(Paciente paciente) async =>
      (await database).insert("pacientes", paciente.toMap());

  //listar pacientes do DB
  Future<List<Paciente>> getPacientes() async {
    final List<Map<String, dynamic>> maps = await (await database).query(
      "pacientes",
      orderBy: "nomeCompleto ASC",
    );
    return List.generate(maps.length, (e) => Paciente.fromMap(maps[e]));
  }

  //inserir atendimento
  Future<int> insertAtendimento(Atendimento atendimento) async =>
      (await database).insert("atendimentos", atendimento.toMap());

  //get atendimento por paciente
  Future<List<Atendimento>> getAtendimentosPorPaciente(int pacienteId) async {
    final List<Map<String, dynamic>> maps = await (await database).query(
      "atendimentos",
      where: "pacienteId = ?",
      whereArgs: [pacienteId],
      orderBy:
          "substr(data, 7, 4) DESC, substr(data, 4, 2) DESC, substr(data, 1, 2) DESC, hora DESC",
    );
    return List.generate(maps.length, (e) => Atendimento.fromMap(maps[e]));
  }
}
