// lib/domain/usecases/autenticacao/verificar_primeira_configuracao_usecase.dart

import 'package:cofre_de_senhas/domain/repositories/i_senha_mestra_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de Uso: Verificar Primeira Configuração
///
/// Responsabilidade: Verificar se é o primeiro acesso ao aplicativo
///
/// Regras de Negócio:
/// - Retorna true se não há senha mestra configurada
/// - Retorna false se já existe senha configurada
/// - Usado para decidir qual tela mostrar ao iniciar o app
class VerificarPrimeiraConfiguracaoUseCase {
  final ISenhaMestraRepository repository;

  VerificarPrimeiraConfiguracaoUseCase(this.repository);

  /// Executa o caso de uso
  ///
  /// Retorna:
  /// - Right(true): É o primeiro acesso (sem senha configurada)
  /// - Right(false): Já foi configurado (tem senha)
  /// - Left(Failure): Erro ao verificar
  Future<Either<Failure, bool>> call() async {
    final result = await repository.existeSenhaMestra();

    return result.fold(
      (failure) => Left(failure),
      (existe) => Right(!existe), // Inverte: não existe = primeira vez
    );
  }
}
