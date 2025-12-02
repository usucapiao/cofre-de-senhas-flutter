import 'package:dartz/dartz.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'dart:convert';

/// Use case para exportar todas as credenciais para um JSON
class ExportarCredenciaisUseCase {
  final ICredencialRepository _credencialRepository;

  ExportarCredenciaisUseCase(this._credencialRepository);

  /// Exporta todas as credenciais para uma string JSON
  /// 
  /// Retorna:
  /// - Right(String) com JSON em caso de sucesso
  /// - Left(Failure) em caso de erro
  Future<Either<Failure, String>> call() async {
    try {
      // 1. Busca todas as credenciais
      final resultadoCredenciais = await _credencialRepository.listarTodas();
      
      return resultadoCredenciais.fold(
        (failure) => Left(failure),
        (credenciais) {
          // 2. Converte credenciais para JSON
          final backup = {
            'versao': '1.0',
            'data_exportacao': DateTime.now().toIso8601String(),
            'total_credenciais': credenciais.length,
            'credenciais': credenciais.map((c) => {
              'id': c.id,
              'nome': c.nome,
              'login': c.login,
              'email': c.email,
              'senha': c.senha, // Já está criptografada
              'notas': c.notas,
              'data_criacao': c.dataCriacao.toIso8601String(),
              'data_modificacao': c.dataModificacao.toIso8601String(),
            }).toList(),
          };
          
          try {
            final jsonString = json.encode(backup);
            return Right(jsonString);
          } catch (e) {
            return Left(DatabaseFailure(
              mensagem: 'Erro ao gerar JSON de backup: ${e.toString()}',
            ));
          }
        },
      );
    } catch (e) {
      return Left(DatabaseFailure(
        mensagem: 'Erro ao exportar credenciais: ${e.toString()}',
      ));
    }
  }
}
