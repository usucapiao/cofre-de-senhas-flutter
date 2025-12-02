import 'package:equatable/equatable.dart';

/// Classe base abstrata para representar falhas no sistema
///
/// Usa o padrão Either (dartz) para tratamento funcional de erros
/// Todas as falhas específicas devem herdar desta classe
abstract class Failure extends Equatable {
  /// Mensagem descritiva do erro
  final String mensagem;

  /// Código de erro opcional para identificação
  final String? codigo;

  const Failure({required this.mensagem, this.codigo});

  @override
  List<Object?> get props => [mensagem, codigo];

  @override
  String toString() => 'Failure(mensagem: $mensagem, codigo: $codigo)';
}

/// Falha relacionada ao banco de dados
class DatabaseFailure extends Failure {
  const DatabaseFailure({required super.mensagem, super.codigo});

  factory DatabaseFailure.erroAoConectar() {
    return const DatabaseFailure(
      mensagem: 'Erro ao conectar com o banco de dados',
      codigo: 'DB_CONNECTION_ERROR',
    );
  }

  factory DatabaseFailure.erroAoConsultar() {
    return const DatabaseFailure(
      mensagem: 'Erro ao consultar dados',
      codigo: 'DB_QUERY_ERROR',
    );
  }

  factory DatabaseFailure.erroAoInserir() {
    return const DatabaseFailure(
      mensagem: 'Erro ao inserir dados',
      codigo: 'DB_INSERT_ERROR',
    );
  }

  factory DatabaseFailure.erroAoAtualizar() {
    return const DatabaseFailure(
      mensagem: 'Erro ao atualizar dados',
      codigo: 'DB_UPDATE_ERROR',
    );
  }

  factory DatabaseFailure.erroAoExcluir() {
    return const DatabaseFailure(
      mensagem: 'Erro ao excluir dados',
      codigo: 'DB_DELETE_ERROR',
    );
  }
}

/// Falha relacionada à criptografia
class CriptografiaFailure extends Failure {
  const CriptografiaFailure({required super.mensagem, super.codigo});

  factory CriptografiaFailure.erroAoCriptografar() {
    return const CriptografiaFailure(
      mensagem: 'Erro ao criptografar dados',
      codigo: 'CRYPTO_ENCRYPT_ERROR',
    );
  }

  factory CriptografiaFailure.erroAoDescriptografar() {
    return const CriptografiaFailure(
      mensagem: 'Erro ao descriptografar dados',
      codigo: 'CRYPTO_DECRYPT_ERROR',
    );
  }

  factory CriptografiaFailure.chaveInvalida() {
    return const CriptografiaFailure(
      mensagem: 'Chave de criptografia inválida',
      codigo: 'CRYPTO_INVALID_KEY',
    );
  }
}

/// Falha relacionada a validação de dados
class ValidacaoFailure extends Failure {
  const ValidacaoFailure({required super.mensagem, super.codigo});

  factory ValidacaoFailure.camposObrigatorios() {
    return const ValidacaoFailure(
      mensagem: 'Preencha todos os campos obrigatórios',
      codigo: 'VALIDATION_REQUIRED_FIELDS',
    );
  }

  factory ValidacaoFailure.emailInvalido() {
    return const ValidacaoFailure(
      mensagem: 'E-mail inválido',
      codigo: 'VALIDATION_INVALID_EMAIL',
    );
  }

  factory ValidacaoFailure.senhaFraca() {
    return const ValidacaoFailure(
      mensagem: 'Senha muito fraca',
      codigo: 'VALIDATION_WEAK_PASSWORD',
    );
  }

  factory ValidacaoFailure.credencialInvalida() {
    return const ValidacaoFailure(
      mensagem: 'Credencial inválida',
      codigo: 'VALIDATION_INVALID_CREDENTIAL',
    );
  }
}

/// Falha quando recurso não é encontrado
class NaoEncontradoFailure extends Failure {
  const NaoEncontradoFailure({required super.mensagem, super.codigo});

  factory NaoEncontradoFailure.credencialNaoEncontrada() {
    return const NaoEncontradoFailure(
      mensagem: 'Credencial não encontrada',
      codigo: 'NOT_FOUND_CREDENTIAL',
    );
  }

  factory NaoEncontradoFailure.senhaMestraNaoEncontrada() {
    return const NaoEncontradoFailure(
      mensagem: 'Senha mestra não encontrada',
      codigo: 'NOT_FOUND_MASTER_PASSWORD',
    );
  }
}

/// Falha relacionada a cache
class CacheFailure extends Failure {
  const CacheFailure({required super.mensagem, super.codigo});

  factory CacheFailure.erroAoLer() {
    return const CacheFailure(
      mensagem: 'Erro ao ler do cache',
      codigo: 'CACHE_READ_ERROR',
    );
  }

  factory CacheFailure.erroAoSalvar() {
    return const CacheFailure(
      mensagem: 'Erro ao salvar no cache',
      codigo: 'CACHE_WRITE_ERROR',
    );
  }
}

/// Falha relacionada a operações de arquivo
class ArquivoFailure extends Failure {
  const ArquivoFailure({required super.mensagem, super.codigo});

  factory ArquivoFailure.erroAoLer() {
    return const ArquivoFailure(
      mensagem: 'Erro ao ler arquivo',
      codigo: 'FILE_READ_ERROR',
    );
  }

  factory ArquivoFailure.erroAoEscrever() {
    return const ArquivoFailure(
      mensagem: 'Erro ao escrever arquivo',
      codigo: 'FILE_WRITE_ERROR',
    );
  }

  factory ArquivoFailure.formatoInvalido() {
    return const ArquivoFailure(
      mensagem: 'Formato de arquivo inválido',
      codigo: 'FILE_INVALID_FORMAT',
    );
  }
}

/// Falha genérica do servidor/sistema
class ServidorFailure extends Failure {
  const ServidorFailure({required super.mensagem, super.codigo});

  factory ServidorFailure.erroDesconhecido() {
    return const ServidorFailure(
      mensagem: 'Erro desconhecido no servidor',
      codigo: 'SERVER_UNKNOWN_ERROR',
    );
  }

  factory ServidorFailure.semConexao() {
    return const ServidorFailure(
      mensagem: 'Sem conexão com o servidor',
      codigo: 'SERVER_NO_CONNECTION',
    );
  }
}
