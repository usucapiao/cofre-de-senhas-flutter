import 'package:cofre_de_senhas/domain/repositories/i_senha_mestra_repository.dart';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de Uso: Autenticar Usuário
///
/// Responsabilidade: Validar a senha mestra e autenticar o usuário
///
/// Regras de Negócio:
/// - Verifica se a conta está bloqueada
/// - Valida a senha digitada contra o hash armazenado
/// - Registra tentativas falhas
/// - Bloqueia após 5 tentativas falhas
/// - Registra acesso bem-sucedido
class AutenticarUsuarioUseCase {
  final ISenhaMestraRepository repository;
  final ICriptografiaService criptografiaService;

  AutenticarUsuarioUseCase({
    required this.repository,
    required this.criptografiaService,
  });

  /// Executa o caso de uso
  ///
  /// Parâmetros:
  /// - [senhaDigitada]: Senha digitada pelo usuário
  ///
  /// Retorna:
  /// - Right(true): Autenticação bem-sucedida
  /// - Right(false): Senha incorreta
  /// - Left(Failure): Conta bloqueada ou erro
  Future<Either<Failure, bool>> call(String senhaDigitada) async {
    // Valida se a senha não está vazia
    if (senhaDigitada.isEmpty) {
      return Left(
        const ValidacaoFailure(
          mensagem: 'A senha não pode estar vazia',
          codigo: 'VALIDATION_SENHA_EMPTY',
        ),
      );
    }

    // 1. Verifica se a conta está bloqueada
    final bloqueioResult = await repository.estaBloqueada();

    final estaBloqueada = bloqueioResult.fold(
      (failure) => false,
      (bloqueada) => bloqueada,
    );

    if (estaBloqueada) {
      return const Left(
        ValidacaoFailure(
          mensagem:
              'Conta bloqueada por excesso de tentativas. '
              'Redefina a senha para desbloquear.',
          codigo: 'AUTH_ACCOUNT_BLOCKED',
        ),
      );
    }

    // 2. Gera hash da senha digitada
    final hashDigitado = criptografiaService.gerarHash(senhaDigitada);

    // 3. Valida o hash
    final validacaoResult = await repository.validarHash(hashDigitado);

    return validacaoResult.fold((failure) => Left(failure), (valido) async {
      if (valido) {
        // Senha correta - registra acesso bem-sucedido
        await repository.registrarAcessoSucesso();
        return const Right(true);
      } else {
        // Senha incorreta - registra tentativa falha
        await repository.registrarTentativaFalha();

        // Verifica se bloqueou após esta tentativa
        final novasTentativasResult = await repository
            .obterTentativasRestantes();
        final novasTentativas = novasTentativasResult.fold(
          (failure) => 0,
          (tentativas) => tentativas,
        );

        if (novasTentativas == 0) {
          return const Left(
            ValidacaoFailure(
              mensagem:
                  'Conta bloqueada por excesso de tentativas. '
                  'Redefina a senha para desbloquear.',
              codigo: 'AUTH_ACCOUNT_BLOCKED',
            ),
          );
        }

        // Retorna false indicando senha incorreta
        return const Right(false);
      }
    });
  }
}
