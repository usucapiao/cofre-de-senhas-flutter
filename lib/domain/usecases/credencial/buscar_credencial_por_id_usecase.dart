import 'package:cofre_de_senhas/domain/entities/credencial.dart';
import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de Uso: Buscar Credencial por ID
///
/// Responsabilidade: Buscar uma credencial específica pelo ID
///
/// Regras de Negócio:
/// - O ID deve ser válido
/// - Retorna erro se não encontrar
class BuscarCredencialPorIdUseCase {
  final ICredencialRepository repository;

  BuscarCredencialPorIdUseCase(this.repository);

  /// Executa o caso de uso
  ///
  /// Parâmetros:
  /// - [id]: ID da credencial a buscar
  ///
  /// Retorna:
  /// - Right(Credencial): Credencial encontrada
  /// - Left(Failure): ID inválido ou credencial não encontrada
  Future<Either<Failure, Credencial>> call(String id) async {
    // Valida se o ID não está vazio
    if (id.isEmpty) {
      return Left(
        const ValidacaoFailure(
          mensagem: 'ID da credencial não pode ser vazio',
          codigo: 'VALIDATION_ID_REQUIRED',
        ),
      );
    }

    // Busca a credencial
    return await repository.buscarPorId(id);
  }
}
