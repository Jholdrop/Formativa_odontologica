# Documentação de Requisitos de Software (DRS) – App Consultório Odontológico

**Padrão de Referência:** ISO/IEC/IEEE 29148:2018

**Versão:** 1.0

---

## 1. Introdução

### 1.1 Finalidade

Este documento especifica os requisitos e a arquitetura do aplicativo móvel de Sistema de Agendamento para Consultório Odontológico. O sistema utiliza o framework Flutter para a interface de usuário e lógica de controle, e o banco de dados SQLite para persistência local de dados.

### 1.2 Escopo do Sistema

O aplicativo destina-se a atendentes e profissionais de consultórios odontológicos. Ele permite o cadastro local de pacientes, a visualização do prontuário e o registro do histórico de atendimentos e procedimentos realizados.

* **O que está no escopo:** Cadastro offline de pacientes, persistência em banco relacional local (SQLite), validação de formulários, visualização do prontuário do paciente e registro de atendimentos vinculados ao paciente.
* **O que está fora de escopo:** Autenticação de usuários (login), sincronização em nuvem (Cloud API), notificações *push* em tempo real, emissão fiscal e gateway de pagamento.

---

## 2. Descrição Geral

### 2.1 Perspectiva do Produto

O produto opera de forma autônoma (*standalone*) em dispositivos móveis (Android/iOS), sem dependência de servidores externos para o seu funcionamento principal. A arquitetura segue o padrão de responsabilidade segregada em camadas simples (UI, Models e Data Access), mantendo o estilo do projeto de referência `sa_formativa_petshop_sqlite`.

### 2.2 Funções do Produto

* Manter registro inicial de Pacientes.
* Visualizar o prontuário do paciente selecionado.
* Registrar atendimentos e procedimentos vinculados a um paciente.
* Listar pacientes cadastrados em ordem alfabética.
* Listar o histórico de atendimentos do paciente em ordem decrescente de data e hora.

### 2.3 Classes e Características dos Usuários

* **Atendente/Profissional do Consultório:** Usuário com nível básico/intermediário de instrução digital que necessita de agilidade no cadastro de pacientes e no registro de atendimentos odontológicos.

---

## 3. Requisitos Funcionais

### RF-001 - Cadastro de Paciente

O sistema deve permitir cadastrar um paciente com os seguintes dados:

* Nome completo
* CPF
* Data de nascimento
* Telefone
* E-mail
* Histórico médico relevante

### RF-002 - Visualização do Prontuário

O sistema deve permitir visualizar o prontuário do paciente selecionado, exibindo seus dados cadastrais e o histórico de atendimentos e procedimentos realizados.

### RF-003 - Registro de Novo Atendimento

O sistema deve permitir registrar um novo atendimento para o paciente selecionado com os seguintes dados:

* Data
* Hora
* Descrição do procedimento
* Dentes envolvidos
* Observações
* Valor cobrado

---

## 4. Modelagem de Dados

Os dados do sistema são persistidos localmente no banco SQLite `odontologico_db`. Assim, pacientes e atendimentos cadastrados continuam armazenados no dispositivo mesmo após fechar e abrir o aplicativo novamente.

### 4.1 Tabela `pacientes`

| Campo | Tipo | Descrição |
| --- | --- | --- |
| id | INTEGER | Chave primária autoincrementável |
| nomeCompleto | TEXT | Nome completo do paciente |
| cpf | TEXT | CPF do paciente |
| dataNascimento | TEXT | Data de nascimento do paciente |
| telefone | TEXT | Telefone para contato |
| email | TEXT | E-mail do paciente |
| historicoMedico | TEXT | Histórico médico relevante |

### 4.2 Tabela `atendimentos`

| Campo | Tipo | Descrição |
| --- | --- | --- |
| id | INTEGER | Chave primária autoincrementável |
| pacienteId | INTEGER | Chave estrangeira vinculada ao paciente |
| data | TEXT | Data do atendimento |
| hora | TEXT | Hora do atendimento |
| descricaoProcedimento | TEXT | Descrição do procedimento realizado |
| dentesEnvolvidos | TEXT | Dentes envolvidos no procedimento |
| observacoes | TEXT | Observações adicionais |
| valorCobrado | REAL | Valor cobrado pelo atendimento |

---

## 5. Estrutura do Projeto

```text
lib/
  main.dart
  model/
    paciente_model.dart
    atendimento_model.dart
  service/
    database_helper.dart
```

### 5.1 Principais Classes

* `Paciente`: representa o registro inicial do paciente.
* `Atendimento`: representa um atendimento/procedimento odontológico.
* `DatabaseHelper`: centraliza a criação do banco SQLite e os métodos simplificados de cadastro e consulta.

---

## 6. Tecnologias Utilizadas

* Flutter
* Dart
* SQLite
* Pacotes `sqflite` e `path`
