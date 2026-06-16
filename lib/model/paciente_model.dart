class Paciente {
  int? id;
  String nomeCompleto;
  String cpf;
  String dataNascimento;
  String telefone;
  String email;
  String historicoMedico;

  Paciente({
    this.id,
    required this.nomeCompleto,
    required this.cpf,
    required this.dataNascimento,
    required this.telefone,
    required this.email,
    required this.historicoMedico,
  });

  Map<String, dynamic> toMap() => {
    "id": id,
    "nomeCompleto": nomeCompleto,
    "cpf": cpf,
    "dataNascimento": dataNascimento,
    "telefone": telefone,
    "email": email,
    "historicoMedico": historicoMedico,
  };

  factory Paciente.fromMap(Map<String, dynamic> map) => Paciente(
    id: map["id"],
    nomeCompleto: map["nomeCompleto"],
    cpf: map["cpf"],
    dataNascimento: map["dataNascimento"],
    telefone: map["telefone"],
    email: map["email"],
    historicoMedico: map["historicoMedico"],
  );
}
