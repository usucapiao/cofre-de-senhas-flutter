import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';

/// Modelo de dados para Chave SSH.
///
/// Responsável pela conversão entre a entidade [ChaveSSH] e o formato de persistência (Map/JSON).
class ChaveSSHModel extends ChaveSSH {
  const ChaveSSHModel({
    required super.id,
    required super.nome,
    required super.chavePublica,
    required super.chavePrivada,
    required super.descricao,
    required super.dataCriacao,
    required super.dataModificacao,
  });

  /// Cria uma instância do modelo a partir da entidade de domínio.
  factory ChaveSSHModel.fromEntity(ChaveSSH entity) {
    return ChaveSSHModel(
      id: entity.id,
      nome: entity.nome,
      chavePublica: entity.chavePublica,
      chavePrivada: entity.chavePrivada,
      descricao: entity.descricao,
      dataCriacao: entity.dataCriacao,
      dataModificacao: entity.dataModificacao,
    );
  }

  /// Cria uma instância do modelo a partir de um Map (banco de dados).
  factory ChaveSSHModel.fromMap(Map<String, dynamic> map) {
    return ChaveSSHModel(
      id: map['id'] ?? '',
      nome: map['nome'] ?? '',
      chavePublica: map['chave_publica'] ?? '',
      chavePrivada: map['chave_privada'] ?? '',
      descricao: map['descricao'] ?? '',
      dataCriacao: DateTime.parse(map['data_criacao']),
      dataModificacao: DateTime.parse(map['data_modificacao']),
    );
  }

  /// Converte o modelo para um Map compatível com o banco de dados.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'chave_publica': chavePublica,
      'chave_privada': chavePrivada,
      'descricao': descricao,
      'data_criacao': dataCriacao.toIso8601String(),
      'data_modificacao': dataModificacao.toIso8601String(),
    };
  }

  /// Converte o modelo de volta para a entidade de domínio.
  ChaveSSH toEntity() {
    return ChaveSSH(
      id: id,
      nome: nome,
      chavePublica: chavePublica,
      chavePrivada: chavePrivada,
      descricao: descricao,
      dataCriacao: dataCriacao,
      dataModificacao: dataModificacao,
    );
  }

  @override
  ChaveSSHModel copyWith({
    String? id,
    String? nome,
    String? chavePublica,
    String? chavePrivada,
    String? descricao,
    DateTime? dataCriacao,
    DateTime? dataModificacao,
  }) {
    return ChaveSSHModel(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      chavePublica: chavePublica ?? this.chavePublica,
      chavePrivada: chavePrivada ?? this.chavePrivada,
      descricao: descricao ?? this.descricao,
      dataCriacao: dataCriacao ?? this.dataCriacao,
      dataModificacao: dataModificacao ?? this.dataModificacao,
    );
  }
}
