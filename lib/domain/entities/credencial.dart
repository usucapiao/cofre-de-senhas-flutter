import 'package:equatable/equatable.dart';

/// Entidade Credencial - Representa uma credencial armazenada no cofre de senhas

class Credencial extends Equatable {
  /// Identificador único da credencial
  final String id;

  /// Nome/título da credencial (ex: "Gmail", "Banco do Brasil")
  final String nome;

  /// Login/usuário utilizado (ex: "usuario@email.com", "12345678900")
  final String login;

  /// E-mail associado à credencial
  final String email;

  /// Senha da credencial (será criptografada no armazenamento)
  final String senha;

  /// Notas adicionais sobre a credencial
  final String notas;

  /// Data de criação da credencial
  final DateTime dataCriacao;

  /// Data da última modificação
  final DateTime dataModificacao;

  const Credencial({
    required this.id,
    required this.nome,
    required this.login,
    required this.email,
    required this.senha,
    required this.notas,
    required this.dataCriacao,
    required this.dataModificacao,
  });

  /// Factory constructor para criar uma nova credencial
  /// Gera automaticamente o ID e as datas
  factory Credencial.nova({
    required String nome,
    required String login,
    required String email,
    required String senha,
    String notas = '',
  }) {
    final agora = DateTime.now();
    return Credencial(
      id: _gerarId(),
      nome: nome,
      login: login,
      email: email,
      senha: senha,
      notas: notas,
      dataCriacao: agora,
      dataModificacao: agora,
    );
  }

  /// Factory constructor para criar uma credencial vazia
  factory Credencial.vazia() {
    final agora = DateTime.now();
    return Credencial(
      id: '',
      nome: '',
      login: '',
      email: '',
      senha: '',
      notas: '',
      dataCriacao: agora,
      dataModificacao: agora,
    );
  }

  /// Cria uma cópia da credencial com campos atualizados
  /// Atualiza automaticamente a dataModificacao
  Credencial copyWith({
    String? id,
    String? nome,
    String? login,
    String? email,
    String? senha,
    String? notas,
    DateTime? dataCriacao,
    DateTime? dataModificacao,
  }) {
    return Credencial(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      login: login ?? this.login,
      email: email ?? this.email,
      senha: senha ?? this.senha,
      notas: notas ?? this.notas,
      dataCriacao: dataCriacao ?? this.dataCriacao,
      dataModificacao: dataModificacao ?? DateTime.now(),
    );
  }

  /// Valida se a credencial possui os campos obrigatórios preenchidos
  bool get isValida {
    return nome.isNotEmpty && login.isNotEmpty && senha.isNotEmpty;
  }

  /// Valida se o nome está preenchido
  bool get temNome => nome.isNotEmpty;

  /// Valida se o login está preenchido
  bool get temLogin => login.isNotEmpty;

  /// Valida se o email está preenchido
  bool get temEmail => email.isNotEmpty;

  /// Valida se a senha está preenchida
  bool get temSenha => senha.isNotEmpty;

  /// Valida se há notas
  bool get temNotas => notas.isNotEmpty;

  /// Retorna true se a credencial foi modificada após a criação
  bool get foiModificada {
    return dataModificacao.isAfter(dataCriacao);
  }

  /// Retorna a quantidade de dias desde a criação
  int get diasDesdeCriacao {
    return DateTime.now().difference(dataCriacao).inDays;
  }

  /// Retorna a quantidade de dias desde a última modificação
  int get diasDesdeModificacao {
    return DateTime.now().difference(dataModificacao).inDays;
  }

  /// Verifica se a credencial corresponde ao termo de busca
  /// Busca nos campos: nome, login e email
  bool correspondeAoBusca(String termo) {
    if (termo.isEmpty) return true;

    final termoLower = termo.toLowerCase();
    return nome.toLowerCase().contains(termoLower) ||
        login.toLowerCase().contains(termoLower) ||
        email.toLowerCase().contains(termoLower);
  }

  /// Retorna uma representação segura da credencial (sem senha)
  String toStringSeguro() {
    return 'Credencial(id: $id, nome: $nome, login: $login, email: $email)';
  }

  @override
  String toString() {
    return 'Credencial(id: $id, nome: $nome, login: $login, email: $email, '
        'senha: [PROTEGIDA], notas: ${notas.isNotEmpty ? '[PRESENTE]' : '[VAZIA]'}, '
        'dataCriacao: $dataCriacao, dataModificacao: $dataModificacao)';
  }

  /// Gera um ID único para a credencial
  /// Usa timestamp + random para garantir unicidade
  static String _gerarId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (DateTime.now().microsecondsSinceEpoch % 10000);
    return '${timestamp}_$random';
  }

  /// Lista de propriedades usadas para comparação
  /// Implementação do Equatable para comparar objetos por valor
  @override
  List<Object?> get props => [
    id,
    nome,
    login,
    email,
    senha,
    notas,
    dataCriacao,
    dataModificacao,
  ];
}
