import 'package:cofre_de_senhas/domain/repositories/i_senha_mestra_repository.dart';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de Uso: Alterar Senha Mestra
///
/// Responsabilidade: Alterar a senha mestra mantendo os dados
///
/// Regras de Negócio:
/// - Requer a senha atual para confirmação
/// - Nova senha deve atender aos requisitos mínimos
/// - Mantém os dados existentes (re-criptografa se necessário)
/// - Atualiza a data de modificação
class AlterarSenhaMestraUseCase {
  final ISenhaMestraRepository repository;
  final ICriptografiaService criptografiaService;

  AlterarSenhaMestraUseCase({
    required this.repository,
    required this.criptografiaService,
  });

  /// Executa o caso de uso
  ///
  /// Parâmetros:
  /// - [senhaAtual]: Senha atual para confirmação
  /// - [novaSenha]: Nova senha a ser configurada
  ///
  /// Retorna:
  /// - Right(Unit): Senha alterada com sucesso
  /// - Left(Failure): Senha atual incorreta ou validação falhou
  Future<Either<Failure, Unit>> call({
    required String senhaAtual,
    required String novaSenha,
  }) async {
    // 1. Valida senha atual
    if (senhaAtual.isEmpty) {
      return Left(
        const ValidacaoFailure(
          mensagem: 'Informe a senha atual',
          codigo: 'VALIDATION_SENHA_ATUAL_EMPTY',
        ),
      );
    }

    // 2. Verifica se a senha atual está correta
    final hashAtual = criptografiaService.gerarHash(senhaAtual);
    final validacaoResult = await repository.validarHash(hashAtual);

    final senhaAtualCorreta = validacaoResult.fold(
      (failure) => false,
      (valida) => valida,
    );

    if (!senhaAtualCorreta) {
      return const Left(
        ValidacaoFailure(
          mensagem: 'Senha atual incorreta',
          codigo: 'AUTH_WRONG_CURRENT_PASSWORD',
        ),
      );
    }

    // 3. Valida a nova senha
    final validacao = _validarNovaSenha(novaSenha, senhaAtual);
    if (validacao != null) {
      return Left(validacao);
    }

    // 4. Obtém a senha mestra atual
    final senhaMestraResult = await repository.obterSenhaMestra();

    return senhaMestraResult.fold((failure) => Left(failure), (
      senhaMestra,
    ) async {
      // 5. Gera hash da nova senha
      final novoHash = criptografiaService.gerarHash(novaSenha);

      // 6. Atualiza a senha mestra
      final senhaMestraAtualizada = senhaMestra.atualizarHash(novoHash);

      // 7. Salva no repositório
      return await repository.atualizarSenhaMestra(senhaMestraAtualizada);
    });
  }

  /// Valida a nova senha
  Failure? _validarNovaSenha(String novaSenha, String senhaAtual) {
    if (novaSenha.isEmpty) {
      return const ValidacaoFailure(
        mensagem: 'A nova senha não pode estar vazia',
        codigo: 'VALIDATION_NOVA_SENHA_EMPTY',
      );
    }
    if (novaSenha.length < 6) {
      return const ValidacaoFailure(
        mensagem: 'A nova senha deve ter no mínimo 6 caracteres',
        codigo: 'VALIDATION_SENHA_TOO_SHORT',
      );
    }

    if (novaSenha.length > 128) {
      return const ValidacaoFailure(
        mensagem: 'A nova senha deve ter no máximo 128 caracteres',
        codigo: 'VALIDATION_SENHA_TOO_LONG',
      );
    }

    if (novaSenha.trim().isEmpty) {
      return const ValidacaoFailure(
        mensagem: 'A nova senha não pode conter apenas espaços',
        codigo: 'VALIDATION_SENHA_ONLY_SPACES',
      );
    }

    // Verifica se a nova senha é diferente da atual
    if (novaSenha == senhaAtual) {
      return const ValidacaoFailure(
        mensagem: 'A nova senha deve ser diferente da senha atual',
        codigo: 'VALIDATION_SENHA_IGUAL_ATUAL',
      );
    }

    return null;
  }
}
