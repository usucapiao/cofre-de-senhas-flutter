import 'package:flutter/foundation.dart';
import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/domain/entities/par_chaves_ssh.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/adicionar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/atualizar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/excluir_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/buscar_chaves_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/buscar_chave_ssh_por_id_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/pesquisar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/gerar_par_chaves_ssh_usecase.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';

/// Controller para gerenciamento de Chaves SSH.
///
/// Gerencia o estado da UI e interage com os UseCases de Chave SSH.
/// Notifica os listeners (UI) sobre mudanças de estado (carregando, erro, sucesso).
class ChaveSSHController extends ChangeNotifier {
  final AdicionarChaveSSHUseCase adicionarUseCase;
  final AtualizarChaveSSHUseCase atualizarUseCase;
  final ExcluirChaveSSHUseCase excluirUseCase;
  final BuscarChavesSSHUseCase buscarUseCase;
  final BuscarChaveSSHPorIdUseCase buscarPorIdUseCase;
  final PesquisarChaveSSHUseCase pesquisarUseCase;
  final GerarParChavesSSHUseCase gerarChavesUseCase;

  ChaveSSHController({
    required this.adicionarUseCase,
    required this.atualizarUseCase,
    required this.excluirUseCase,
    required this.buscarUseCase,
    required this.buscarPorIdUseCase,
    required this.pesquisarUseCase,
    required this.gerarChavesUseCase,
  });

  List<ChaveSSH> _chaves = [];
  ChaveSSH? _chaveSelecionada;
  bool _carregando = false;
  Failure? _erro;
  String _termoPesquisa = '';

  List<ChaveSSH> get chaves => _chaves;
  ChaveSSH? get chaveSelecionada => _chaveSelecionada;
  bool get carregando => _carregando;
  Failure? get erro => _erro;
  String get termoPesquisa => _termoPesquisa;
  bool get temErro => _erro != null;
  String? get mensagemErro => _erro?.mensagem;

  Future<void> carregarChaves({
    String ordenarPor = 'nome',
    String ordem = 'asc',
  }) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await buscarUseCase(ordenarPor: ordenarPor, ordem: ordem);

    result.fold(
      (failure) {
        _erro = failure;
        _chaves = [];
      },
      (chaves) {
        _erro = null;
        _chaves = chaves;
      },
    );

    _carregando = false;
    notifyListeners();
  }

  Future<bool> adicionarChave(ChaveSSH chave) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await adicionarUseCase(chave);

    final sucesso = result.fold(
      (failure) {
        _erro = failure;
        return false;
      },
      (_) {
        _erro = null;
        return true;
      },
    );

    _carregando = false;
    notifyListeners();

    if (sucesso) {
      await carregarChaves();
    }

    return sucesso;
  }

  Future<bool> atualizarChave(ChaveSSH chave) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await atualizarUseCase(chave);

    final sucesso = result.fold(
      (failure) {
        _erro = failure;
        return false;
      },
      (_) {
        _erro = null;
        return true;
      },
    );

    _carregando = false;
    notifyListeners();

    if (sucesso) {
      await carregarChaves();
    }

    return sucesso;
  }

  Future<bool> excluirChave(String id) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await excluirUseCase(id);

    final sucesso = result.fold(
      (failure) {
        _erro = failure;
        return false;
      },
      (_) {
        _erro = null;
        return true;
      },
    );

    _carregando = false;
    notifyListeners();

    if (sucesso) {
      await carregarChaves();
    }

    return sucesso;
  }

  Future<void> pesquisarChaves(String termo) async {
    _termoPesquisa = termo;
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await pesquisarUseCase(termo);

    result.fold(
      (failure) {
        _erro = failure;
        _chaves = [];
      },
      (chaves) {
        _erro = null;
        _chaves = chaves;
      },
    );

    _carregando = false;
    notifyListeners();
  }

  Future<ParChavesSSH?> gerarParChaves({String comentario = ''}) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await gerarChavesUseCase(comentario: comentario);

    final par = result.fold(
      (failure) {
        _erro = failure;
        return null;
      },
      (par) => par,
    );

    _carregando = false;
    notifyListeners();

    return par;
  }

  void limparErro() {
    _erro = null;
    notifyListeners();
  }
}
