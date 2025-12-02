import 'package:cofre_de_senhas/domain/entities/credencial.dart';
import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de Uso: Adicionar Credencial
///
/// Responsabilidade: Adicionar uma nova credencial ao cofre
///
/// Regras de Negócio:
/// - A credencial deve ter nome, login e senha obrigatórios
/// - Valida os dados antes de salvar
/// - Gera ID automático se não fornecido
class AdicionarCredencialUseCase {
  final ICredencialRepository repository;

  AdicionarCredencialUseCase(this.repository);

  /// Executa o caso de uso
  ///
  /// Parâmetros:
  /// - [credencial]: Credencial a ser adicionada
  ///
  /// Retorna:
  /// - Right(Unit): Credencial adicionada com sucesso
  /// - Left(Failure): Falha na validação ou ao adicionar
  Future<Either<Failure, Unit>> call(Credencial credencial) async {
    // Valida campos obrigatórios individualmente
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

    // Adiciona a credencial
    return await repository.adicionar(credencial);
  }

  /// Valida formato do e-mail
  bool _isEmailValido(String email) {
    final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return regex.hasMatch(email);
  }
}
