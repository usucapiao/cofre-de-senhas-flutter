import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

/// Entidade ChaveSSH - Representa uma chave SSH armazenada no cofre
class ChaveSSH extends Equatable {
  /// Identificador único da chave
  final String id;

  /// Nome/título da chave (ex: "Servidor AWS", "GitLab Pessoal")
  final String nome;

  /// Chave Pública (OpenSSH format)
  final String chavePublica;

  /// Chave Privada (PEM/OpenSSH format) - será criptografada no armazenamento
  final String chavePrivada;

  /// Descrição ou notas adicionais
  final String descricao;

  /// Data de criação
  final DateTime dataCriacao;

  /// Data da última modificação
  final DateTime dataModificacao;

  const ChaveSSH({
    required this.id,
    required this.nome,
    required this.chavePublica,
    required this.chavePrivada,
    required this.descricao,
    required this.dataCriacao,
    required this.dataModificacao,
  });

  /// Factory constructor para criar uma nova chave
  factory ChaveSSH.nova({
    required String nome,
    required String chavePublica,
    required String chavePrivada,
    String descricao = '',
  }) {
    final agora = DateTime.now();
    return ChaveSSH(
      id: const Uuid().v4(),
      nome: nome,
      chavePublica: chavePublica,
      chavePrivada: chavePrivada,
      descricao: descricao,
      dataCriacao: agora,
      dataModificacao: agora,
    );
  }

  /// Cria uma cópia da chave com os campos atualizados
  ChaveSSH copyWith({
    String? id,
    String? nome,
    String? chavePublica,
    String? chavePrivada,
    String? descricao,
    DateTime? dataCriacao,
    DateTime? dataModificacao,
  }) {
    return ChaveSSH(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      chavePublica: chavePublica ?? this.chavePublica,
      chavePrivada: chavePrivada ?? this.chavePrivada,
      descricao: descricao ?? this.descricao,
      dataCriacao: dataCriacao ?? this.dataCriacao,
      dataModificacao: dataModificacao ?? this.dataModificacao,
    );
  }

  /// Valida se a chave tem os campos obrigatórios preenchidos
  bool get isValida => temNome && temChavePublica;

  bool get temNome => nome.trim().isNotEmpty;
  bool get temChavePublica => chavePublica.trim().isNotEmpty;
  bool get temChavePrivada => chavePrivada.trim().isNotEmpty;

  @override
  List<Object?> get props => [
        id,
        nome,
        chavePublica,
        chavePrivada,
        descricao,
        dataCriacao,
        dataModificacao,
      ];
}
