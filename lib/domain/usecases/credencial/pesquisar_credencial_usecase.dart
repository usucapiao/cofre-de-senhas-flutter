import 'package:cofre_de_senhas/domain/entities/credencial.dart';
import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de Uso: Pesquisar Credencial
///
/// Responsabilidade: Pesquisar credenciais por termo de busca
///
/// Regras de Negócio:
/// - Busca em nome, login e email
/// - Case-insensitive
/// - Retorna lista vazia se não encontrar
/// - Termo vazio retorna todas as credenciais
class PesquisarCredencialUseCase {
  final ICredencialRepository repository;

  PesquisarCredencialUseCase(this.repository);

  /// Executa o caso de uso
  ///
  /// Parâmetros:
  /// - [termo]: Termo a buscar (pode ser vazio)
  ///
  /// Retorna:
  /// - `Right(List<Credencial>)`: Lista de credenciais encontradas
  /// - `Left(Failure)`: Erro ao pesquisar
  Future<Either<Failure, List<Credencial>>> call(String termo) async {
    // Normaliza o termo de busca
    final termoNormalizado = termo.trim();

    // Se o termo estiver vazio, retorna todas as credenciais
    if (termoNormalizado.isEmpty) {
      return await repository.listarTodas();
    }

    // Pesquisa no repositório
    final result = await repository.pesquisar(termoNormalizado);

    return result.fold((failure) => Left(failure), (credenciais) {
      // Ordena os resultados por relevância
      final credenciaisOrdenadas = _ordenarPorRelevancia(
        credenciais,
        termoNormalizado,
      );

      return Right(credenciaisOrdenadas);
    });
  }

  /// Ordena credenciais por relevância em relação ao termo
  /// Prioriza correspondências no nome, depois login, depois email
  List<Credencial> _ordenarPorRelevancia(
    List<Credencial> credenciais,
    String termo,
  ) {
    final lista = List<Credencial>.from(credenciais);
    final termoLower = termo.toLowerCase();

    lista.sort((a, b) {
      final pontuacaoA = _calcularPontuacao(a, termoLower);
      final pontuacaoB = _calcularPontuacao(b, termoLower);

      return pontuacaoB.compareTo(pontuacaoA);
    });

    return lista;
  }

  /// Calcula pontuação de relevância
  int _calcularPontuacao(Credencial credencial, String termoLower) {
    int pontuacao = 0;

    final nomeLower = credencial.nome.toLowerCase();
    final loginLower = credencial.login.toLowerCase();
    final emailLower = credencial.email.toLowerCase();

    // Correspondência exata no nome = 100 pontos
    if (nomeLower == termoLower) {
      pontuacao += 100;
    }
    // Nome começa com o termo = 50 pontos
    else if (nomeLower.startsWith(termoLower)) {
      pontuacao += 50;
    }
    // Nome contém o termo = 25 pontos
    else if (nomeLower.contains(termoLower)) {
      pontuacao += 25;
    }

    // Login começa com o termo = 30 pontos
    if (loginLower.startsWith(termoLower)) {
      pontuacao += 30;
    }
    // Login contém o termo = 15 pontos
    else if (loginLower.contains(termoLower)) {
      pontuacao += 15;
    }

    // Email contém o termo = 10 pontos
    if (emailLower.contains(termoLower)) {
      pontuacao += 10;
    }

    return pontuacao;
  }
}
