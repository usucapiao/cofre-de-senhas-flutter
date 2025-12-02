import 'package:cofre_de_senhas/domain/entities/credencial.dart';
import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de Uso: Buscar Todas as Credenciais
///
/// Responsabilidade: Buscar todas as credenciais armazenadas
///
/// Regras de Negócio:
/// - Retorna lista vazia se não houver credenciais
/// - Ordena por data de criação (mais recente primeiro)
class BuscarCredenciaisUseCase {
  final ICredencialRepository repository;

  BuscarCredenciaisUseCase(this.repository);

  /// Executa o caso de uso
  ///
  /// Parâmetros opcionais:
  /// - [ordenarPor]: Campo para ordenação ('nome', 'dataCriacao', 'dataModificacao')
  /// - [ordem]: 'asc' ou 'desc' (padrão: 'desc')
  ///
  /// Retorna:
  /// - `Right(List<Credencial>)`: Lista de credenciais (pode ser vazia)
  /// - `Left(Failure)`: Erro ao buscar credenciais
  Future<Either<Failure, List<Credencial>>> call({
    String ordenarPor = 'dataCriacao',
    String ordem = 'desc',
  }) async {
    final result = await repository.listarTodas();

    return result.fold((failure) => Left(failure), (credenciais) {
      // Ordena as credenciais conforme solicitado
      final credenciaisOrdenadas = _ordenarCredenciais(
        credenciais,
        ordenarPor,
        ordem,
      );

      return Right(credenciaisOrdenadas);
    });
  }

  /// Ordena a lista de credenciais
  List<Credencial> _ordenarCredenciais(
    List<Credencial> credenciais,
    String ordenarPor,
    String ordem,
  ) {
    final lista = List<Credencial>.from(credenciais);

    switch (ordenarPor) {
      case 'nome':
        lista.sort((a, b) {
          final comparacao = a.nome.toLowerCase().compareTo(
            b.nome.toLowerCase(),
          );
          return ordem == 'asc' ? comparacao : -comparacao;
        });
        break;

      case 'dataModificacao':
        lista.sort((a, b) {
          final comparacao = a.dataModificacao.compareTo(b.dataModificacao);
          return ordem == 'asc' ? comparacao : -comparacao;
        });
        break;

      case 'dataCriacao':
      default:
        lista.sort((a, b) {
          final comparacao = a.dataCriacao.compareTo(b.dataCriacao);
          return ordem == 'asc' ? comparacao : -comparacao;
        });
        break;
    }

    return lista;
  }
}
