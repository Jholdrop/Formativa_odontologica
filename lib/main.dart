import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sa_formativa_odontologico_sqlite/model/atendimento_model.dart';
import 'package:sa_formativa_odontologico_sqlite/model/paciente_model.dart';
import 'package:sa_formativa_odontologico_sqlite/service/database_helper.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Consultorio Odontologico',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const PacientesPage(),
    );
  }
}

class PacientesPage extends StatefulWidget {
  const PacientesPage({super.key});

  @override
  State<PacientesPage> createState() => _PacientesPageState();
}

class _PacientesPageState extends State<PacientesPage> {
  final DatabaseHelper db = DatabaseHelper();
  late Future<List<Paciente>> pacientes;

  @override
  void initState() {
    super.initState();
    carregarPacientes();
  }

  void carregarPacientes() {
    pacientes = db.getPacientes();
  }

  Future<void> abrirCadastro() async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CadastroPacientePage()),
    );

    if (salvou == true) {
      setState(carregarPacientes);
    }
  }

  Future<void> abrirProntuario(Paciente paciente) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProntuarioPage(paciente: paciente)),
    );
    setState(carregarPacientes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pacientes')),
      body: FutureBuilder<List<Paciente>>(
        future: pacientes,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final lista = snapshot.data!;

          if (lista.isEmpty) {
            return const Center(child: Text('Nenhum paciente cadastrado.'));
          }

          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (context, index) {
              final paciente = lista[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(paciente.nomeCompleto),
                  subtitle: Text('CPF: ${paciente.cpf}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => abrirProntuario(paciente),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: abrirCadastro,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class CadastroPacientePage extends StatefulWidget {
  const CadastroPacientePage({super.key});

  @override
  State<CadastroPacientePage> createState() => _CadastroPacientePageState();
}

class _CadastroPacientePageState extends State<CadastroPacientePage> {
  final formKey = GlobalKey<FormState>();
  final nomeController = TextEditingController();
  final cpfController = TextEditingController();
  final nascimentoController = TextEditingController();
  final telefoneController = TextEditingController();
  final emailController = TextEditingController();
  final historicoController = TextEditingController();
  final DatabaseHelper db = DatabaseHelper();

  @override
  void dispose() {
    nomeController.dispose();
    cpfController.dispose();
    nascimentoController.dispose();
    telefoneController.dispose();
    emailController.dispose();
    historicoController.dispose();
    super.dispose();
  }

  Future<void> salvar() async {
    if (!formKey.currentState!.validate()) return;

    await db.insertPaciente(
      Paciente(
        nomeCompleto: nomeController.text,
        cpf: cpfController.text,
        dataNascimento: nascimentoController.text,
        telefone: telefoneController.text,
        email: emailController.text,
        historicoMedico: historicoController.text,
      ),
    );

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastrar Paciente')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CampoTexto(controller: nomeController, label: 'Nome completo'),
            CampoTexto(controller: cpfController, label: 'CPF'),
            CampoTexto(
              controller: nascimentoController,
              label: 'Data de nascimento',
              hint: 'dd/mm/aaaa',
              keyboardType: TextInputType.datetime,
              inputFormatters: [DataTextInputFormatter()],
              validator: validarData,
            ),
            CampoTexto(controller: telefoneController, label: 'Telefone'),
            CampoTexto(controller: emailController, label: 'E-mail'),
            CampoTexto(
              controller: historicoController,
              label: 'Historico medico relevante',
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: salvar,
              child: const Text('Salvar paciente'),
            ),
          ],
        ),
      ),
    );
  }
}

class ProntuarioPage extends StatefulWidget {
  final Paciente paciente;

  const ProntuarioPage({super.key, required this.paciente});

  @override
  State<ProntuarioPage> createState() => _ProntuarioPageState();
}

class _ProntuarioPageState extends State<ProntuarioPage> {
  final DatabaseHelper db = DatabaseHelper();
  late Future<List<Atendimento>> atendimentos;

  @override
  void initState() {
    super.initState();
    carregarAtendimentos();
  }

  void carregarAtendimentos() {
    atendimentos = db.getAtendimentosPorPaciente(widget.paciente.id!);
  }

  Future<void> abrirCadastroAtendimento() async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CadastroAtendimentoPage(paciente: widget.paciente),
      ),
    );

    if (salvou == true) {
      setState(carregarAtendimentos);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paciente = widget.paciente;

    return Scaffold(
      appBar: AppBar(title: const Text('Prontuario')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dados do paciente',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  InfoLinha(
                    titulo: 'Nome completo',
                    valor: paciente.nomeCompleto,
                  ),
                  InfoLinha(titulo: 'CPF', valor: paciente.cpf),
                  InfoLinha(
                    titulo: 'Data de nascimento',
                    valor: paciente.dataNascimento,
                  ),
                  InfoLinha(titulo: 'Telefone', valor: paciente.telefone),
                  InfoLinha(titulo: 'E-mail', valor: paciente.email),
                  InfoLinha(
                    titulo: 'Historico medico relevante',
                    valor: paciente.historicoMedico,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: abrirCadastroAtendimento,
            icon: const Icon(Icons.add),
            label: const Text('Registrar novo atendimento'),
          ),
          const Divider(height: 32),
          Text(
            'Historico de atendimentos',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<Atendimento>>(
            future: atendimentos,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final lista = snapshot.data!;

              if (lista.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Text('Nenhum atendimento registrado.'),
                );
              }

              return Column(
                children: lista.map((atendimento) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            atendimento.descricaoProcedimento,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          InfoLinha(
                            titulo: 'Data',
                            valor: '${atendimento.data} as ${atendimento.hora}',
                          ),
                          InfoLinha(
                            titulo: 'Dentes envolvidos',
                            valor: atendimento.dentesEnvolvidos,
                          ),
                          InfoLinha(
                            titulo: 'Observacoes',
                            valor: atendimento.observacoes,
                          ),
                          InfoLinha(
                            titulo: 'Valor cobrado',
                            valor:
                                'R\$ ${atendimento.valorCobrado.toStringAsFixed(2)}',
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: abrirCadastroAtendimento,
        tooltip: 'Registrar novo atendimento',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class CadastroAtendimentoPage extends StatefulWidget {
  final Paciente paciente;

  const CadastroAtendimentoPage({super.key, required this.paciente});

  @override
  State<CadastroAtendimentoPage> createState() =>
      _CadastroAtendimentoPageState();
}

class _CadastroAtendimentoPageState extends State<CadastroAtendimentoPage> {
  final formKey = GlobalKey<FormState>();
  final dataController = TextEditingController();
  final horaController = TextEditingController();
  final descricaoController = TextEditingController();
  final dentesController = TextEditingController();
  final observacoesController = TextEditingController();
  final valorController = TextEditingController();
  final DatabaseHelper db = DatabaseHelper();

  @override
  void dispose() {
    dataController.dispose();
    horaController.dispose();
    descricaoController.dispose();
    dentesController.dispose();
    observacoesController.dispose();
    valorController.dispose();
    super.dispose();
  }

  Future<void> salvar() async {
    if (!formKey.currentState!.validate()) return;

    final valor = double.parse(valorController.text.replaceAll(',', '.'));

    await db.insertAtendimento(
      Atendimento(
        pacienteId: widget.paciente.id!,
        data: dataController.text,
        hora: horaController.text,
        descricaoProcedimento: descricaoController.text,
        dentesEnvolvidos: dentesController.text,
        observacoes: observacoesController.text,
        valorCobrado: valor,
      ),
    );

    if (mounted) Navigator.pop(context, true);
  }

  String? validarValor(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Preencha este campo';
    }

    final valor = double.tryParse(value.replaceAll(',', '.'));
    if (valor == null) return 'Digite um valor valido';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Atendimento')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              widget.paciente.nomeCompleto,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            CampoTexto(
              controller: dataController,
              label: 'Data',
              hint: 'dd/mm/aaaa',
              keyboardType: TextInputType.datetime,
              inputFormatters: [DataTextInputFormatter()],
              validator: validarData,
            ),
            CampoTexto(
              controller: horaController,
              label: 'Hora',
              hint: 'hh:mm',
              keyboardType: TextInputType.datetime,
              inputFormatters: [HoraTextInputFormatter()],
              validator: validarHora,
            ),
            CampoTexto(
              controller: descricaoController,
              label: 'Descricao do procedimento',
              maxLines: 3,
            ),
            CampoTexto(
              controller: dentesController,
              label: 'Dentes envolvidos',
            ),
            CampoTexto(
              controller: observacoesController,
              label: 'Observacoes',
              maxLines: 3,
            ),
            CampoTexto(
              controller: valorController,
              label: 'Valor cobrado',
              keyboardType: TextInputType.number,
              validator: validarValor,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: salvar,
              child: const Text('Salvar atendimento'),
            ),
          ],
        ),
      ),
    );
  }
}

class CampoTexto extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const CampoTexto({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
        validator:
            validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Preencha este campo';
              }
              return null;
            },
      ),
    );
  }
}

class InfoLinha extends StatelessWidget {
  final String titulo;
  final String valor;

  const InfoLinha({super.key, required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(valor),
        ],
      ),
    );
  }
}

class DataTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final numeros = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final buffer = StringBuffer();

    for (var i = 0; i < numeros.length && i < 8; i++) {
      if (i == 2 || i == 4) buffer.write('/');
      buffer.write(numeros[i]);
    }

    final texto = buffer.toString();
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

class HoraTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final numeros = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final buffer = StringBuffer();

    for (var i = 0; i < numeros.length && i < 4; i++) {
      if (i == 2) buffer.write(':');
      buffer.write(numeros[i]);
    }

    final texto = buffer.toString();
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

String? validarData(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Preencha este campo';
  }

  final partes = value.split('/');
  if (partes.length != 3 || value.length != 10) {
    return 'Use o formato dd/mm/aaaa';
  }

  final dia = int.tryParse(partes[0]);
  final mes = int.tryParse(partes[1]);
  final ano = int.tryParse(partes[2]);

  if (dia == null || mes == null || ano == null) {
    return 'Use apenas numeros';
  }

  final data = DateTime.tryParse(
    '${ano.toString().padLeft(4, '0')}-'
    '${mes.toString().padLeft(2, '0')}-'
    '${dia.toString().padLeft(2, '0')}',
  );

  if (data == null ||
      data.day != dia ||
      data.month != mes ||
      data.year != ano) {
    return 'Digite uma data valida';
  }

  return null;
}

String? validarHora(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Preencha este campo';
  }

  final partes = value.split(':');
  if (partes.length != 2 || value.length != 5) {
    return 'Use o formato hh:mm';
  }

  final hora = int.tryParse(partes[0]);
  final minuto = int.tryParse(partes[1]);

  if (hora == null || minuto == null) return 'Use apenas numeros';
  if (hora < 0 || hora > 23 || minuto < 0 || minuto > 59) {
    return 'Digite uma hora valida';
  }

  return null;
}
