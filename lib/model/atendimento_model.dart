class Atendimento {
  int? id;
  int pacienteId;
  String data;
  String hora;
  String descricaoProcedimento;
  String dentesEnvolvidos;
  String observacoes;
  double valorCobrado;

  Atendimento({
    this.id,
    required this.pacienteId,
    required this.data,
    required this.hora,
    required this.descricaoProcedimento,
    required this.dentesEnvolvidos,
    required this.observacoes,
    required this.valorCobrado,
  });

  Map<String, dynamic> toMap() => {
    "id": id,
    "pacienteId": pacienteId,
    "data": data,
    "hora": hora,
    "descricaoProcedimento": descricaoProcedimento,
    "dentesEnvolvidos": dentesEnvolvidos,
    "observacoes": observacoes,
    "valorCobrado": valorCobrado,
  };

  factory Atendimento.fromMap(Map<String, dynamic> map) => Atendimento(
    id: map["id"],
    pacienteId: map["pacienteId"],
    data: map["data"],
    hora: map["hora"],
    descricaoProcedimento: map["descricaoProcedimento"],
    dentesEnvolvidos: map["dentesEnvolvidos"],
    observacoes: map["observacoes"],
    valorCobrado: (map["valorCobrado"] as num).toDouble(),
  );
}
