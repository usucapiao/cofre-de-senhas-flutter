// Exceção base para o sistema
///
/// Todas as exceções específicas devem herdar desta classe
abstract class AppException implements Exception {
  final String mensagem;
  final String? codigo;
  final dynamic erro;
  final StackTrace? stackTrace;

  const AppException({
    required this.mensagem,
    this.codigo,
    this.erro,
    this.stackTrace,
  });

  @override
  String toString() {
    return 'AppException(mensagem: $mensagem, codigo: $codigo, erro: $erro)';
  }
}

/// Exceção relacionada ao banco de dados
class DatabaseException extends AppException {
  const DatabaseException({
    required super.mensagem,
    super.codigo,
    super.erro,
    super.stackTrace,
  });

  factory DatabaseException.falhaConexao() {
    return const DatabaseException(
      mensagem: 'Falha ao conectar com o banco de dados',
      codigo: 'DB_CONNECTION_FAILED',
    );
  }

  factory DatabaseException.falhaOperacao(String operacao) {
    return DatabaseException(
      mensagem: 'Falha ao executar operação: $operacao',
      codigo: 'DB_OPERATION_FAILED',
    );
  }
}

/// Exceção relacionada à criptografia
class CriptografiaException extends AppException {
  const CriptografiaException({
    required super.mensagem,
    super.codigo,
    super.erro,
    super.stackTrace,
  });

  factory CriptografiaException.falhaCriptografia() {
    return const CriptografiaException(
      mensagem: 'Falha ao criptografar dados',
      codigo: 'CRYPTO_ENCRYPT_FAILED',
    );
  }

  factory CriptografiaException.falhaDescriptografia() {
    return const CriptografiaException(
      mensagem: 'Falha ao descriptografar dados',
      codigo: 'CRYPTO_DECRYPT_FAILED',
    );
  }

  factory CriptografiaException.chaveInvalida() {
    return const CriptografiaException(
      mensagem: 'Chave de criptografia inválida',
      codigo: 'CRYPTO_INVALID_KEY',
    );
  }
}

/// Exceção quando recurso não é encontrado
class NaoEncontradoException extends AppException {
  const NaoEncontradoException({
    required super.mensagem,
    super.codigo,
    super.erro,
    super.stackTrace,
  });

  factory NaoEncontradoException.credencialNaoEncontrada(String id) {
    return NaoEncontradoException(
      mensagem: 'Credencial com ID $id não encontrada',
      codigo: 'NOT_FOUND_CREDENTIAL',
    );
  }

  factory NaoEncontradoException.senhaMestraNaoEncontrada() {
    return const NaoEncontradoException(
      mensagem: 'Senha mestra não configurada',
      codigo: 'NOT_FOUND_MASTER_PASSWORD',
    );
  }
}

/// Exceção de validação
class ValidacaoException extends AppException {
  final Map<String, String>? errosPorCampo;

  const ValidacaoException({
    required super.mensagem,
    super.codigo,
    this.errosPorCampo,
    super.erro,
    super.stackTrace,
  });

  factory ValidacaoException.camposObrigatorios(List<String> campos) {
    return ValidacaoException(
      mensagem: 'Campos obrigatórios não preenchidos: ${campos.join(", ")}',
      codigo: 'VALIDATION_REQUIRED_FIELDS',
    );
  }

  factory ValidacaoException.dadosInvalidos(Map<String, String> erros) {
    return ValidacaoException(
      mensagem: 'Dados inválidos',
      codigo: 'VALIDATION_INVALID_DATA',
      errosPorCampo: erros,
    );
  }
}

/// Exceção de autenticação
class AutenticacaoException extends AppException {
  const AutenticacaoException({
    required super.mensagem,
    super.codigo,
    super.erro,
    super.stackTrace,
  });

  factory AutenticacaoException.senhaIncorreta() {
    return const AutenticacaoException(
      mensagem: 'Senha incorreta',
      codigo: 'AUTH_WRONG_PASSWORD',
    );
  }

  factory AutenticacaoException.contaBloqueada() {
    return const AutenticacaoException(
      mensagem: 'Conta bloqueada por excesso de tentativas',
      codigo: 'AUTH_ACCOUNT_BLOCKED',
    );
  }

  factory AutenticacaoException.sessaoExpirada() {
    return const AutenticacaoException(
      mensagem: 'Sessão expirada',
      codigo: 'AUTH_SESSION_EXPIRED',
    );
  }
}

/// Exceção relacionada a cache
class CacheException extends AppException {
  const CacheException({
    required super.mensagem,
    super.codigo,
    super.erro,
    super.stackTrace,
  });

  factory CacheException.falhaLeitura() {
    return const CacheException(
      mensagem: 'Falha ao ler do cache',
      codigo: 'CACHE_READ_FAILED',
    );
  }

  factory CacheException.falhaEscrita() {
    return const CacheException(
      mensagem: 'Falha ao escrever no cache',
      codigo: 'CACHE_WRITE_FAILED',
    );
  }
}
