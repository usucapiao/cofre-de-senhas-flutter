import 'package:dartz/dartz.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/domain/entities/credencial.dart';
import 'dart:convert';

/// Use case para importar credenciais de um arquivo JSON de backup
class ImportarCredenciaisUseCase {
  final ICredencialRepository _credencialRepository;

  ImportarCredenciaisUseCase(this._credencialRepository);

  /// Importa credenciais de uma string JSON
  ///
  /// [jsonBackup] - String JSON contendo as credenciais
  /// [substituirExistentes] - Se true, substitui credenciais com mesmo ID
  ///
  /// Retorna:
  /// - Right(int) com número de credenciais importadas
  /// - Left(Failure) em caso de erro
  Future<Either<Failure, int>> call(
    String jsonBackup, {
    bool substituirExistentes = false,
  }) async {
    try {
      // 1. Parse do JSON
      final Map<String, dynamic> backup;
      try {
        backup = json.decode(jsonBackup) as Map<String, dynamic>;
      } catch (e) {
        return Left(
          ArquivoFailure(
            mensagem: 'Formato de backup inválido: ${e.toString()}',
          ),
        );
      }

      // 2. Valida estrutura do backup
      if (!backup.containsKey('versao') ||
          !backup.containsKey('credenciais') ||
          backup['credenciais'] is! List) {
        return Left(ArquivoFailure.formatoInvalido());
      }

      final credenciaisJson = backup['credenciais'] as List;
      int importadas = 0;

      // 3. Importa cada credencial
      for (final credJson in credenciaisJson) {
        try {
          final credencial = Credencial(
            id: credJson['id'] as String,
            nome: credJson['nome'] as String,
            login: credJson['login'] as String,
            email: credJson['email'] as String,
            senha: credJson['senha'] as String, // Já está criptografada
            notas: credJson['notas'] as String? ?? '',
            dataCriacao: DateTime.parse(credJson['data_criacao'] as String),
            dataModificacao: DateTime.parse(
              credJson['data_modificacao'] as String,
            ),
          );

          // Verifica se já existe
          if (substituirExistentes) {
            // Tenta atualizar, se não existir, insere
            final existeResult = await _credencialRepository.existe(
              credencial.id,
            );
            final existe = existeResult.fold((_) => false, (e) => e);

            if (existe) {
              await _credencialRepository.atualizar(credencial);
            } else {
              await _credencialRepository.adicionar(credencial);
            }
          } else {
            // Apenas adiciona se não existir
            final existeResult = await _credencialRepository.existe(
              credencial.id,
            );
            final existe = existeResult.fold((_) => false, (e) => e);

            if (!existe) {
              await _credencialRepository.adicionar(credencial);
            }
          }

          importadas++;
        } catch (e) {
          // Continua com próxima credencial em caso de erro
          continue;
        }
      }

      return Right(importadas);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao importar credenciais: ${e.toString()}',
        ),
      );
    }
  }
}
