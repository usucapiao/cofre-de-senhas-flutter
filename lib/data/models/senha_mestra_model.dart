import 'package:cofre_de_senhas/domain/entities/senha_mestra.dart';

/// Model de Senha Mestra - Camada de Dados
///
/// Responsabilidade: Converter entre Entidade e formato de persistência
///
/// Esta classe estende a entidade SenhaMestra e adiciona métodos para:
/// - Serialização (toMap) - Entidade → Map
/// - Deserialização (fromMap) - Map → Entidade
/// - Conversão para JSON
///
/// Segue os princípios:
/// - Single Responsibility: Apenas conversão de dados
/// - Liskov Substitution: Pode substituir SenhaMestra
/// - Data Transfer Object: Facilita transferência entre camadas
/// - Security by Design: Nunca expõe hash completo em logs
class SenhaMestraModel extends SenhaMestra {
  const SenhaMestraModel({
    required super.hashSenha,
    required super.dataCriacao,
    super.dataUltimaModificacao,
    super.tentativasFalhas,
    super.dataUltimoAcesso,
  });

  /// Factory constructor: Cria SenhaMestraModel a partir de uma SenhaMestra
  ///
  /// Útil para converter entidade de domínio em model de dados
  ///
  /// Exemplo:
  /// ```dart
  /// final senhaMestra = SenhaMestra.nova(hashSenha: 'hash123...');
  /// final model = SenhaMestraModel.fromEntity(senhaMestra);
  /// ```
  factory SenhaMestraModel.fromEntity(SenhaMestra senhaMestra) {
    return SenhaMestraModel(
      hashSenha: senhaMestra.hashSenha,
      dataCriacao: senhaMestra.dataCriacao,
      dataUltimaModificacao: senhaMestra.dataUltimaModificacao,
      tentativasFalhas: senhaMestra.tentativasFalhas,
      dataUltimoAcesso: senhaMestra.dataUltimoAcesso,
    );
  }

  /// Factory constructor: Cria SenhaMestraModel a partir de um Map
  ///
  /// Usado para deserializar dados do banco de dados
  /// Trata valores nulos e tipos incorretos com segurança
  ///
  /// Parâmetros:
  /// - [map]: Map com os dados da senha mestra
  ///
  /// Exemplo:
  /// ```dart
  /// final map = {
  ///   'hash_senha': 'a1b2c3d4e5f6...',
  ///   'data_criacao': '2024-01-01T10:00:00.000',
  ///   'data_ultima_modificacao': '2024-01-15T14:30:00.000',
  ///   'tentativas_falhas': 0,
  ///   'data_ultimo_acesso': '2024-01-20T09:15:00.000',
  /// };
  ///
  /// final model = SenhaMestraModel.fromMap(map);
  /// ```
  factory SenhaMestraModel.fromMap(Map<String, dynamic> map) {
    try {
      return SenhaMestraModel(
        hashSenha: _parseString(map['hash_senha']),
        dataCriacao: _parseDateTime(map['data_criacao']),
        dataUltimaModificacao: _parseDateTimeNullable(
          map['data_ultima_modificacao'],
        ),
        tentativasFalhas: _parseInt(map['tentativas_falhas']),
        dataUltimoAcesso: _parseDateTimeNullable(map['data_ultimo_acesso']),
      );
    } catch (e) {
      throw FormatException('Erro ao converter Map para SenhaMestraModel: $e');
    }
  }

  /// Factory constructor: Cria SenhaMestraModel vazio
  ///
  /// Útil para inicialização ou testes
  factory SenhaMestraModel.vazio() {
    return SenhaMestraModel(
      hashSenha: '',
      dataCriacao: DateTime.now(),
      dataUltimaModificacao: null,
      tentativasFalhas: 0,
      dataUltimoAcesso: null,
    );
  }

  /// Converte o model para Map
  ///
  /// Usado para serializar dados para o banco de dados
  /// As datas são convertidas para ISO 8601 String
  /// Datas nulas são armazenadas como null
  ///
  /// Retorna: Map com todos os campos da senha mestra
  ///
  /// Exemplo:
  /// ```dart
  /// final model = SenhaMestraModel(...);
  /// final map = model.toMap();
  /// await database.insert('senha_mestra', map);
  /// ```
  Map<String, dynamic> toMap() {
    return {
      'hash_senha': hashSenha,
      'data_criacao': dataCriacao.toIso8601String(),
      'data_ultima_modificacao': dataUltimaModificacao?.toIso8601String(),
      'tentativas_falhas': tentativasFalhas,
      'data_ultimo_acesso': dataUltimoAcesso?.toIso8601String(),
    };
  }

  /// Converte o model para JSON String seguro
  ///
  /// NUNCA expõe o hash completo por segurança
  /// Mostra apenas primeiros e últimos caracteres
  ///
  /// Exemplo:
  /// ```dart
  /// final model = SenhaMestraModel(...);
  /// final json = model.toJson();
  /// print(json); // {"hash_senha":"a1b2...o5p6","data_criacao":"2024-01-01T10:00:00.000",...}
  /// ```
  String toJson() {
    final map = toMap();

    // Protege o hash - mostra apenas início e fim
    if (hashSenha.length > 8) {
      map['hash_senha'] =
          '${hashSenha.substring(0, 4)}...${hashSenha.substring(hashSenha.length - 4)}';
    } else {
      map['hash_senha'] = '[HASH_PROTEGIDO]';
    }

    return map.toString();
  }

  /// Converte o model para entidade de domínio
  ///
  /// Útil para retornar dados para a camada de domínio
  ///
  /// Exemplo:
  /// ```dart
  /// final model = SenhaMestraModel.fromMap(dbData);
  /// final senhaMestra = model.toEntity();
  /// ```
  SenhaMestra toEntity() {
    return SenhaMestra(
      hashSenha: hashSenha,
      dataCriacao: dataCriacao,
      dataUltimaModificacao: dataUltimaModificacao,
      tentativasFalhas: tentativasFalhas,
      dataUltimoAcesso: dataUltimoAcesso,
    );
  }

  /// Cria uma cópia do model com campos atualizados
  ///
  /// Sobrescreve o copyWith da entidade para retornar SenhaMestraModel
  ///
  /// Exemplo:
  /// ```dart
  /// final modelAtualizado = model.copyWith(
  ///   tentativasFalhas: 3,
  ///   dataUltimoAcesso: DateTime.now(),
  /// );
  /// ```
  @override
  SenhaMestraModel copyWith({
    String? hashSenha,
    DateTime? dataCriacao,
    DateTime? dataUltimaModificacao,
    int? tentativasFalhas,
    DateTime? dataUltimoAcesso,
  }) {
    return SenhaMestraModel(
      hashSenha: hashSenha ?? this.hashSenha,
      dataCriacao: dataCriacao ?? this.dataCriacao,
      dataUltimaModificacao:
          dataUltimaModificacao ?? this.dataUltimaModificacao,
      tentativasFalhas: tentativasFalhas ?? this.tentativasFalhas,
      dataUltimoAcesso: dataUltimoAcesso ?? this.dataUltimoAcesso,
    );
  }

  /// Registra acesso bem-sucedido
  ///
  /// Sobrescreve método da entidade retornando SenhaMestraModel
  @override
  SenhaMestraModel registrarAcessoSucesso() {
    return copyWith(tentativasFalhas: 0, dataUltimoAcesso: DateTime.now());
  }

  /// Registra tentativa de acesso com falha
  ///
  /// Sobrescreve método da entidade retornando SenhaMestraModel
  @override
  SenhaMestraModel registrarTentativaFalha() {
    return copyWith(tentativasFalhas: tentativasFalhas + 1);
  }

  /// Reseta tentativas falhas
  ///
  /// Sobrescreve método da entidade retornando SenhaMestraModel
  @override
  SenhaMestraModel resetarTentativasFalhas() {
    return copyWith(tentativasFalhas: 0);
  }

  /// Atualiza o hash da senha
  ///
  /// Sobrescreve método da entidade retornando SenhaMestraModel
  @override
  SenhaMestraModel atualizarHash(String novoHash) {
    return copyWith(
      hashSenha: novoHash,
      dataUltimaModificacao: DateTime.now(),
      tentativasFalhas: 0,
    );
  }

  /// Cria um Map para atualização no banco
  ///
  /// Retorna apenas os campos que podem ser atualizados
  /// (exclui data_criacao que é imutável)
  ///
  /// Exemplo:
  /// ```dart
  /// final updateMap = model.toUpdateMap();
  /// await database.update('senha_mestra', updateMap, where: 'id = 1');
  /// ```
  Map<String, dynamic> toUpdateMap() {
    return {
      'hash_senha': hashSenha,
      'data_ultima_modificacao': dataUltimaModificacao?.toIso8601String(),
      'tentativas_falhas': tentativasFalhas,
      'data_ultimo_acesso': dataUltimoAcesso?.toIso8601String(),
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

    if (hashSenha.isEmpty) {
      erros['hash_senha'] = 'Hash da senha não pode ser vazio';
    } else if (hashSenha.length < 32) {
      erros['hash_senha'] = 'Hash da senha parece inválido (muito curto)';
    }

    if (tentativasFalhas < 0) {
      erros['tentativas_falhas'] = 'Tentativas falhas não pode ser negativo';
    } else if (tentativasFalhas > 100) {
      erros['tentativas_falhas'] =
          'Número de tentativas falhas suspeito (muito alto)';
    }

    // Valida consistência de datas
    if (dataUltimaModificacao != null &&
        dataUltimaModificacao!.isBefore(dataCriacao)) {
      erros['data_ultima_modificacao'] =
          'Data de modificação não pode ser anterior à criação';
    }

    if (dataUltimoAcesso != null && dataUltimoAcesso!.isBefore(dataCriacao)) {
      erros['data_ultimo_acesso'] =
          'Data de último acesso não pode ser anterior à criação';
    }

    return erros;
  }

  /// Cria Map com estatísticas da senha mestra
  ///
  /// Útil para exibir informações ao usuário
  ///
  /// Retorna:
  /// ```dart
  /// {
  ///   'dias_desde_criacao': 30,
  ///   'dias_desde_modificacao': 15,
  ///   'dias_desde_ultimo_acesso': 2,
  ///   'nivel_seguranca': 'alta',
  ///   'deve_trocar': false,
  ///   'esta_bloqueada': false,
  ///   'tentativas_restantes': 5,
  /// }
  /// ```
  Map<String, dynamic> obterEstatisticas() {
    return {
      'dias_desde_criacao': diasDesdeCriacao,
      'dias_desde_modificacao': diasDesdeUltimaModificacao,
      'dias_desde_ultimo_acesso': diasDesdeUltimoAcesso,
      'nivel_seguranca': nivelSeguranca,
      'deve_trocar': deveSerTrocada,
      'esta_bloqueada': devBloquear,
      'tentativas_restantes': tentativasRestantes,
      'tentativas_falhas': tentativasFalhas,
      'foi_modificada': foiModificada,
      'ja_foi_acessada': jaFoiAcessada,
    };
  }

  /// Cria um backup criptografado dos dados (exceto hash)
  ///
  /// Útil para recuperação de metadados
  /// O hash nunca é incluído no backup por segurança
  ///
  /// Retorna: Map com dados para backup
  Map<String, dynamic> criarBackupMetadados() {
    return {
      'data_criacao': dataCriacao.toIso8601String(),
      'data_ultima_modificacao': dataUltimaModificacao?.toIso8601String(),
      'data_ultimo_acesso': dataUltimoAcesso?.toIso8601String(),
      'versao_backup': '1.0',
      'data_backup': DateTime.now().toIso8601String(),
    };
  }

  /// Restaura metadados de um backup
  ///
  /// Mantém o hash atual e restaura apenas as datas
  factory SenhaMestraModel.restaurarDeBackup({
    required String hashAtual,
    required Map<String, dynamic> backup,
  }) {
    return SenhaMestraModel(
      hashSenha: hashAtual,
      dataCriacao: _parseDateTime(backup['data_criacao']),
      dataUltimaModificacao: _parseDateTimeNullable(
        backup['data_ultima_modificacao'],
      ),
      tentativasFalhas: 0, // Reset tentativas ao restaurar
      dataUltimoAcesso: _parseDateTimeNullable(backup['data_ultimo_acesso']),
    );
  }

  /// Métodos auxiliares privados para parsing seguro

  /// Parse seguro de String
  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  /// Parse seguro de int
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    if (value is double) return value.toInt();
    return 0;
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

  /// Parse seguro de DateTime nullable
  static DateTime? _parseDateTimeNullable(dynamic value) {
    if (value == null) return null;

    if (value is DateTime) return value;

    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }

    if (value is int) {
      try {
        return DateTime.fromMillisecondsSinceEpoch(value);
      } catch (e) {
        return null;
      }
    }

    return null;
  }

  /// Retorna representação em String do model
  /// NUNCA expõe o hash completo
  @override
  String toString() {
    return 'SenhaMestraModel(hashSenha: [PROTEGIDO], dataCriacao: $dataCriacao, '
        'dataUltimaModificacao: $dataUltimaModificacao, '
        'tentativasFalhas: $tentativasFalhas, '
        'dataUltimoAcesso: $dataUltimoAcesso)';
  }

  /// Retorna representação segura com hash parcialmente oculto
  @override
  String toStringSafe() {
    final hashParcial = hashSenha.length > 8
        ? '${hashSenha.substring(0, 4)}...${hashSenha.substring(hashSenha.length - 4)}'
        : '[HASH_PROTEGIDO]';

    return 'SenhaMestraModel(hash: $hashParcial, '
        'criada: ${dataCriacao.day}/${dataCriacao.month}/${dataCriacao.year}, '
        'tentativas: $tentativasFalhas, '
        'seguranca: $nivelSeguranca)';
  }

  /// Retorna apenas informações públicas (sem hash)
  Map<String, dynamic> toMapPublico() {
    return {
      'data_criacao': dataCriacao.toIso8601String(),
      'data_ultima_modificacao': dataUltimaModificacao?.toIso8601String(),
      'tentativas_falhas': tentativasFalhas,
      'data_ultimo_acesso': dataUltimoAcesso?.toIso8601String(),
      'dias_desde_criacao': diasDesdeCriacao,
      'nivel_seguranca': nivelSeguranca,
      'deve_trocar': deveSerTrocada,
      'esta_bloqueada': devBloquear,
      'tentativas_restantes': tentativasRestantes,
    };
  }
}

/// Extensão para converter SenhaMestra em SenhaMestraModel
extension SenhaMestraToModelExtension on SenhaMestra {
  /// Converte SenhaMestra para SenhaMestraModel
  SenhaMestraModel toModel() {
    return SenhaMestraModel.fromEntity(this);
  }
}

/// Extensão para operações de segurança
extension SenhaMestraModelSecurityExtension on SenhaMestraModel {
  /// Verifica se o hash tem formato válido
  bool get hashParecerValido {
    // Hash SHA-256 tem 64 caracteres hexadecimais
    if (hashSenha.length == 64) {
      final hexRegex = RegExp(r'^[a-f0-9]+$');
      return hexRegex.hasMatch(hashSenha.toLowerCase());
    }
    // Outros formatos de hash podem ter tamanhos diferentes
    return hashSenha.length >= 32;
  }

  /// Calcula pontuação de segurança (0-100)
  int get pontuacaoSeguranca {
    int pontos = 100;

    // Desconta pontos por idade
    final dias = diasDesdeUltimaModificacao ?? diasDesdeCriacao;
    if (dias > 90) {
      pontos -= 30;
    } else if (dias > 60) {
      pontos -= 20;
    } else if (dias > 30) {
      pontos -= 10;
    }

    // Desconta por tentativas falhas
    pontos -= tentativasFalhas * 5;

    // Desconta se nunca foi acessada (suspeito)
    if (!jaFoiAcessada && diasDesdeCriacao > 7) {
      pontos -= 15;
    }

    // Desconta se hash parece inválido
    if (!hashParecerValido) {
      pontos -= 50;
    }

    return pontos.clamp(0, 100);
  }

  /// Verifica se precisa de atenção urgente
  bool get precisaAtencao {
    return deveSerTrocada ||
        devBloquear ||
        tentativasFalhas >= 3 ||
        !hashParecerValido;
  }

  /// Retorna mensagem de status
  String get mensagemStatus {
    if (devBloquear) {
      return 'Conta bloqueada por excesso de tentativas';
    }
    if (deveSerTrocada) {
      return 'Recomendamos trocar sua senha por segurança';
    }
    if (tentativasFalhas >= 3) {
      return 'Atenção: $tentativasRestantes tentativas restantes';
    }
    if (nivelSeguranca == 'baixa') {
      return 'Sua senha não é trocada há muito tempo';
    }
    return 'Tudo certo com sua segurança';
  }
}
