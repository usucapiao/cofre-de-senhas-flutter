// lib/data/models/credencial_model.dart

import 'package:cofre_de_senhas/domain/entities/credencial.dart';

/// Model de Credencial - Camada de Dados
///
/// Responsabilidade: Converter entre Entidade e formato de persistência
///
/// Esta classe estende a entidade Credencial e adiciona métodos para:
/// - Serialização (toMap) - Entidade → Map
/// - Deserialização (fromMap) - Map → Entidade
/// - Conversão para JSON
///
/// Segue os princípios:
/// - Single Responsibility: Apenas conversão de dados
/// - Liskov Substitution: Pode substituir Credencial
/// - Data Transfer Object: Facilita transferência entre camadas
class CredencialModel extends Credencial {
  const CredencialModel({
    required super.id,
    required super.nome,
    required super.login,
    required super.email,
    required super.senha,
    required super.notas,
    required super.dataCriacao,
    required super.dataModificacao,
  });

  /// Factory constructor: Cria CredencialModel a partir de uma Credencial
  ///
  /// Útil para converter entidade de domínio em model de dados
  ///
  /// Exemplo:
  /// ```dart
  /// final credencial = Credencial.nova(...);
  /// final model = CredencialModel.fromEntity(credencial);
  /// ```
  factory CredencialModel.fromEntity(Credencial credencial) {
    return CredencialModel(
      id: credencial.id,
      nome: credencial.nome,
      login: credencial.login,
      email: credencial.email,
      senha: credencial.senha,
      notas: credencial.notas,
      dataCriacao: credencial.dataCriacao,
      dataModificacao: credencial.dataModificacao,
    );
  }

  /// Factory constructor: Cria CredencialModel a partir de um Map
  ///
  /// Usado para deserializar dados do banco de dados
  /// Trata valores nulos e tipos incorretos com segurança
  ///
  /// Parâmetros:
  /// - [map]: Map com os dados da credencial
  ///
  /// Exemplo:
  /// ```dart
  /// final map = {
  ///   'id': '123',
  ///   'nome': 'Gmail',
  ///   'login': 'user@gmail.com',
  ///   'email': 'user@gmail.com',
  ///   'senha': 'encrypted_password',
  ///   'notas': 'Minha conta principal',
  ///   'data_criacao': '2024-01-01T10:00:00.000',
  ///   'data_modificacao': '2024-01-02T15:30:00.000',
  /// };
  ///
  /// final model = CredencialModel.fromMap(map);
  /// ```
  factory CredencialModel.fromMap(Map<String, dynamic> map) {
    try {
      return CredencialModel(
        id: _parseString(map['id']),
        nome: _parseString(map['nome']),
        login: _parseString(map['login']),
        email: _parseString(map['email']),
        senha: _parseString(map['senha']),
        notas: _parseString(map['notas']),
        dataCriacao: _parseDateTime(map['data_criacao']),
        dataModificacao: _parseDateTime(map['data_modificacao']),
      );
    } catch (e) {
      throw FormatException('Erro ao converter Map para CredencialModel: $e');
    }
  }

  /// Factory constructor: Cria CredencialModel vazio
  ///
  /// Útil para inicialização ou testes
  factory CredencialModel.vazio() {
    final agora = DateTime.now();
    return CredencialModel(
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

  /// Converte o model para Map
  ///
  /// Usado para serializar dados para o banco de dados
  /// As datas são convertidas para ISO 8601 String
  ///
  /// Retorna: Map com todos os campos da credencial
  ///
  /// Exemplo:
  /// ```dart
  /// final model = CredencialModel(...);
  /// final map = model.toMap();
  /// await database.insert('credenciais', map);
  /// ```
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'login': login,
      'email': email,
      'senha': senha,
      'notas': notas,
      'data_criacao': dataCriacao.toIso8601String(),
      'data_modificacao': dataModificacao.toIso8601String(),
    };
  }

  /// Converte o model para JSON String
  ///
  /// Útil para exportação ou log
  ///
  /// Parâmetros:
  /// - [ocultarSenha]: Se true, substitui a senha por asteriscos (padrão: true)
  ///
  /// Exemplo:
  /// ```dart
  /// final model = CredencialModel(...);
  /// final json = model.toJson(ocultarSenha: true);
  /// print(json); // {"id":"123","nome":"Gmail","senha":"********",...}
  /// ```
  String toJson({bool ocultarSenha = true}) {
    final map = toMap();

    if (ocultarSenha) {
      map['senha'] = '********';
    }

    return map.toString();
  }

  /// Converte o model para entidade de domínio
  ///
  /// Útil para retornar dados para a camada de domínio
  ///
  /// Exemplo:
  /// ```dart
  /// final model = CredencialModel.fromMap(dbData);
  /// final credencial = model.toEntity();
  /// ```
  Credencial toEntity() {
    return Credencial(
      id: id,
      nome: nome,
      login: login,
      email: email,
      senha: senha,
      notas: notas,
      dataCriacao: dataCriacao,
      dataModificacao: dataModificacao,
    );
  }

  /// Cria uma cópia do model com campos atualizados
  ///
  /// Sobrescreve o copyWith da entidade para retornar CredencialModel
  ///
  /// Exemplo:
  /// ```dart
  /// final modelAtualizado = model.copyWith(
  ///   nome: 'Novo Nome',
  ///   senha: 'nova_senha_criptografada',
  /// );
  /// ```
  @override
  CredencialModel copyWith({
    String? id,
    String? nome,
    String? login,
    String? email,
    String? senha,
    String? notas,
    DateTime? dataCriacao,
    DateTime? dataModificacao,
  }) {
    return CredencialModel(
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

  /// Cria um Map para atualização no banco
  ///
  /// Retorna apenas os campos que podem ser atualizados
  /// (exclui id e data_criacao)
  ///
  /// Exemplo:
  /// ```dart
  /// final updateMap = model.toUpdateMap();
  /// await database.update('credenciais', updateMap, where: 'id = ?');
  /// ```
  Map<String, dynamic> toUpdateMap() {
    return {
      'nome': nome,
      'login': login,
      'email': email,
      'senha': senha,
      'notas': notas,
      'data_modificacao': dataModificacao.toIso8601String(),
    };
  }

  /// Valida se todos os campos obrigatórios estão presentes e válidos
  ///
  /// Retorna: Map com erros encontrados (vazio se válido)
  ///
  /// Exemplo:
  /// ```dart
  /// final erros = model.validar();
  /// if (erros.isEmpty) {
  ///   await salvar(model);
  /// } else {
  ///   print('Erros: $erros');
  /// }
  /// ```
  Map<String, String> validar() {
    final erros = <String, String>{};

    if (id.isEmpty) {
      erros['id'] = 'ID não pode ser vazio';
    }

    if (nome.isEmpty) {
      erros['nome'] = 'Nome é obrigatório';
    } else if (nome.length > 255) {
      erros['nome'] = 'Nome não pode ter mais de 255 caracteres';
    }

    if (login.isEmpty) {
      erros['login'] = 'Login é obrigatório';
    } else if (login.length > 255) {
      erros['login'] = 'Login não pode ter mais de 255 caracteres';
    }

    if (senha.isEmpty) {
      erros['senha'] = 'Senha é obrigatória';
    }

    if (email.isNotEmpty) {
      final emailRegex = RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      );
      if (!emailRegex.hasMatch(email)) {
        erros['email'] = 'E-mail inválido';
      } else if (email.length > 255) {
        erros['email'] = 'E-mail não pode ter mais de 255 caracteres';
      }
    }

    if (notas.length > 1000) {
      erros['notas'] = 'Notas não podem ter mais de 1000 caracteres';
    }

    return erros;
  }

  /// Métodos auxiliares privados para parsing seguro

  /// Parse seguro de String
  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  /// Parse seguro de DateTime
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();

    if (value is DateTime) return value;

    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }

    if (value is int) {
      try {
        return DateTime.fromMillisecondsSinceEpoch(value);
      } catch (e) {
        return DateTime.now();
      }
    }

    return DateTime.now();
  }

  /// Retorna representação em String do model
  @override
  String toString() {
    return 'CredencialModel(id: $id, nome: $nome, login: $login, '
        'email: $email, senha: [PROTEGIDA], notas: ${notas.isNotEmpty ? '[PRESENTE]' : '[VAZIA]'}, '
        'dataCriacao: $dataCriacao, dataModificacao: $dataModificacao)';
  }

  /// Retorna representação segura (sem dados sensíveis)
  String toStringSafe() {
    return 'CredencialModel(id: $id, nome: $nome, login: ${login.substring(0, 3)}***, '
        'email: ${email.isNotEmpty ? '${email.split('@')[0]}@***' : ''})';
  }
}

/// Extensão para trabalhar com listas de CredencialModel
extension CredencialModelListExtension on List<CredencialModel> {
  /// Converte lista de models para lista de entidades
  List<Credencial> toEntities() {
    return map((model) => model.toEntity()).toList();
  }

  /// Converte lista de models para lista de Maps
  List<Map<String, dynamic>> toMaps() {
    return map((model) => model.toMap()).toList();
  }

  /// Filtra credenciais por termo de busca
  List<CredencialModel> filtrar(String termo) {
    if (termo.isEmpty) return this;

    final termoLower = termo.toLowerCase();
    return where((model) {
      return model.nome.toLowerCase().contains(termoLower) ||
          model.login.toLowerCase().contains(termoLower) ||
          model.email.toLowerCase().contains(termoLower);
    }).toList();
  }

  /// Ordena por nome
  List<CredencialModel> ordenarPorNome({bool crescente = true}) {
    final lista = List<CredencialModel>.from(this);
    lista.sort((a, b) {
      final comparacao = a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
      return crescente ? comparacao : -comparacao;
    });
    return lista;
  }

  /// Ordena por data de criação
  List<CredencialModel> ordenarPorDataCriacao({bool crescente = true}) {
    final lista = List<CredencialModel>.from(this);
    lista.sort((a, b) {
      final comparacao = a.dataCriacao.compareTo(b.dataCriacao);
      return crescente ? comparacao : -comparacao;
    });
    return lista;
  }

  /// Ordena por data de modificação
  List<CredencialModel> ordenarPorDataModificacao({bool crescente = true}) {
    final lista = List<CredencialModel>.from(this);
    lista.sort((a, b) {
      final comparacao = a.dataModificacao.compareTo(b.dataModificacao);
      return crescente ? comparacao : -comparacao;
    });
    return lista;
  }
}

/// Extensão para converter Credencial em CredencialModel
extension CredencialToModelExtension on Credencial {
  /// Converte Credencial para CredencialModel
  CredencialModel toModel() {
    return CredencialModel.fromEntity(this);
  }
}

/// Extensão para trabalhar com listas de Credencial
extension CredencialListToModelExtension on List<Credencial> {
  /// Converte lista de entidades para lista de models
  List<CredencialModel> toModels() {
    return map((credencial) => credencial.toModel()).toList();
  }
}
