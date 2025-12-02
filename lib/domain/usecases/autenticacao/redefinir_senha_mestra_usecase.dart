// lib/domain/usecases/autenticacao/redefinir_senha_mestra_usecase.dart

import 'package:cofre_de_senhas/domain/entities/senha_mestra.dart';
import 'package:cofre_de_senhas/domain/repositories/i_senha_mestra_repository.dart';
import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de Uso: Redefinir Senha Mestra
///
/// Responsabilidade: Redefinir a senha mestra apagando todos os dados
///
/// Regras de Negócio:
/// - APAGA TODOS OS DADOS DO COFRE (irreversível)
/// - Usuário deve confirmar explicitamente
/// - Remove todas as credenciais
/// - Cria nova senha mestra
/// - Usado quando o usuário esqueceu a senha
class RedefinirSenhaMestraUseCase {
  final ISenhaMestraRepository senhaMestraRepository;
  final ICredencialRepository credencialRepository;
  final ICriptografiaService criptografiaService;

  RedefinirSenhaMestraUseCase({
    required this.senhaMestraRepository,
    required this.credencialRepository,
    required this.criptografiaService,
  });

  /// Executa o caso de uso
  ///
  /// Parâmetros:
  /// - [novaSenha]: Nova senha mestra a ser configurada
  /// - [confirmacao]: Confirmação explícita do usuário (deve ser true)
  ///
  /// Retorna:
  /// - Right(Unit): Senha redefinida com sucesso (dados apagados)
  /// - Left(Failure): Validação falhou ou erro ao redefinir
  Future<Either<Failure, Unit>> call({
    required String novaSenha,
    required bool confirmacao,
  }) async {
    // 1. Valida confirmação do usuário
    if (!confirmacao) {
      return Left(
        const ValidacaoFailure(
          mensagem: 'É necessário confirmar que deseja apagar todos os dados',
          codigo: 'VALIDATION_CONFIRMACAO_REQUIRED',
        ),
      );
    }

    // 2. Valida a nova senha
    final validacao = _validarSenha(novaSenha);
    if (validacao != null) {
      return Left(validacao);
    }

    // 3. Apaga todas as credenciais
    final excluirCredenciaisResult = await credencialRepository.excluirTodas();

    // Se falhar ao excluir credenciais, retorna erro
    if (excluirCredenciaisResult.isLeft()) {
      return Left(
        const DatabaseFailure(
          mensagem: 'Erro ao apagar credenciais durante redefinição',
          codigo: 'DB_DELETE_ALL_FAILED',
        ),
      );
    }

    // 4. Gera hash da nova senha
    final novoHash = criptografiaService.gerarHash(novaSenha);

    // 5. Cria nova senha mestra
    final novaSenhaMestra = SenhaMestra.nova(hashSenha: novoHash);

    // 6. Redefine a senha mestra no repositório
    return await senhaMestraRepository.redefinirSenhaMestra(novaSenhaMestra);
  }

  /// Valida os requisitos da senha
  Failure? _validarSenha(String senha) {
    if (senha.isEmpty) {
      return const ValidacaoFailure(
        mensagem: 'A senha não pode estar vazia',
        codigo: 'VALIDATION_SENHA_EMPTY',
      );
    }

    if (senha.length < 6) {
      return const ValidacaoFailure(
        mensagem: 'A senha deve ter no mínimo 6 caracteres',
        codigo: 'VALIDATION_SENHA_TOO_SHORT',
      );
    }

    if (senha.length > 128) {
      return const ValidacaoFailure(
        mensagem: 'A senha deve ter no máximo 128 caracteres',
        codigo: 'VALIDATION_SENHA_TOO_LONG',
      );
    }

    if (senha.trim().isEmpty) {
      return const ValidacaoFailure(
        mensagem: 'A senha não pode conter apenas espaços',
        codigo: 'VALIDATION_SENHA_ONLY_SPACES',
      );
    }

    return null;
  }
}
