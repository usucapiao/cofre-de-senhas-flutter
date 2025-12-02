import 'package:cofre_de_senhas/domain/entities/credencial.dart';
import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de Uso: Atualizar Credencial
///
/// Responsabilidade: Atualizar uma credencial existente
///
/// Regras de Negócio:
/// - A credencial deve existir
/// - Valida os novos dados antes de atualizar
/// - Atualiza automaticamente a data de modificação
class AtualizarCredencialUseCase {
  final ICredencialRepository repository;

  AtualizarCredencialUseCase(this.repository);

  /// Executa o caso de uso
  ///
  /// Parâmetros:
  /// - [credencial]: Credencial com dados atualizados
  ///
  /// Retorna:
  /// - Right(Unit): Credencial atualizada com sucesso
  /// - Left(Failure): Falha na validação ou ao atualizar
  Future<Either<Failure, Unit>> call(Credencial credencial) async {
    // Valida se o ID está presente
    if (credencial.id.isEmpty) {
      return Left(
        const ValidacaoFailure(
          mensagem: 'ID da credencial não pode ser vazio',
          codigo: 'VALIDATION_ID_REQUIRED',
        ),
      );
    }

    // Verifica se a credencial existe
    final existeResult = await repository.existe(credencial.id);

    final existe = existeResult.fold((failure) => false, (existe) => existe);

    if (!existe) {
      return Left(NaoEncontradoFailure.credencialNaoEncontrada());
    }

    // Valida os dados da credencial
    if (!credencial.isValida) {
      return Left(ValidacaoFailure.credencialInvalida());
    }

    // Valida campos obrigatórios
    if (!credencial.temNome) {
      return Left(
        const ValidacaoFailure(
          mensagem: 'O campo Nome é obrigatório',
          codigo: 'VALIDATION_NOME_REQUIRED',
        ),
      );
    }

    if (!credencial.temLogin) {
      return Left(
        const ValidacaoFailure(
          mensagem: 'O campo Login é obrigatório',
          codigo: 'VALIDATION_LOGIN_REQUIRED',
        ),
      );
    }

    if (!credencial.temSenha) {
      return Left(
        const ValidacaoFailure(
          mensagem: 'O campo Senha é obrigatório',
          codigo: 'VALIDATION_SENHA_REQUIRED',
        ),
      );
    }

    // Valida formato do e-mail se fornecido
    if (credencial.temEmail && !_isEmailValido(credencial.email)) {
      return Left(ValidacaoFailure.emailInvalido());
    }

    // Atualiza a credencial com nova data de modificação
    final credencialAtualizada = credencial.copyWith(
      dataModificacao: DateTime.now(),
    );

    return await repository.atualizar(credencialAtualizada);
  }

  /// Valida formato do e-mail
  bool _isEmailValido(String email) {
    final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return regex.hasMatch(email);
  }
}
