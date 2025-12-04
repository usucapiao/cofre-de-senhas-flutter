import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de uso para buscar e listar chaves SSH.
///
/// Permite ordenação dos resultados em memória.
class BuscarChavesSSHUseCase {
  final IChaveSSHRepository repository;

  BuscarChavesSSHUseCase(this.repository);

  /// Busca todas as chaves SSH com opções de ordenação.
  ///
  /// [ordenarPor] - Campo para ordenação ('nome', 'dataCriacao', 'dataModificacao').
  /// [ordem] - Direção da ordenação ('asc', 'desc').
  Future<Either<Failure, List<ChaveSSH>>> call({
    String ordenarPor = 'nome',
    String ordem = 'asc',
  }) async {
    final result = await repository.listarTodas();

    return result.map((lista) {
      // Ordenação em memória (já que o Hive é NoSQL simples)
      final listaOrdenada = List<ChaveSSH>.from(lista);

      listaOrdenada.sort((a, b) {
        int compare;
        switch (ordenarPor) {
          case 'dataCriacao':
            compare = a.dataCriacao.compareTo(b.dataCriacao);
            break;
          case 'dataModificacao':
            compare = a.dataModificacao.compareTo(b.dataModificacao);
            break;
          case 'nome':
          default:
            compare = a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
        }

        return ordem == 'desc' ? -compare : compare;
      });

      return listaOrdenada;
    });
  }
}
