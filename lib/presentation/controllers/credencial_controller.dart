import 'package:flutter/foundation.dart';
import 'package:cofre_de_senhas/domain/entities/credencial.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/adicionar_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/atualizar_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/excluir_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/buscar_credenciais_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/buscar_credencial_por_id_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/pesquisar_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/exportar_credenciais_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/importar_credenciais_usecase.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';

class CredencialController extends ChangeNotifier {
  final AdicionarCredencialUseCase adicionarUseCase;
  final AtualizarCredencialUseCase atualizarUseCase;
  final ExcluirCredencialUseCase excluirUseCase;
  final BuscarCredenciaisUseCase buscarUseCase;
  final BuscarCredencialPorIdUseCase buscarPorIdUseCase;
  final PesquisarCredencialUseCase pesquisarUseCase;
  final ExportarCredenciaisUseCase exportarUseCase;
  final ImportarCredenciaisUseCase importarUseCase;

  CredencialController({
    required this.adicionarUseCase,
    required this.atualizarUseCase,
    required this.excluirUseCase,
    required this.buscarUseCase,
    required this.buscarPorIdUseCase,
    required this.pesquisarUseCase,
    required this.exportarUseCase,
    required this.importarUseCase,
  });

  List<Credencial> _credenciais = [];
  Credencial? _credencialSelecionada;
  bool _carregando = false;
  Failure? _erro;
  String _termoPesquisa = '';

  List<Credencial> get credenciais => _credenciais;
  Credencial? get credencialSelecionada => _credencialSelecionada;
  bool get carregando => _carregando;
  Failure? get erro => _erro;
  String get termoPesquisa => _termoPesquisa;
  bool get temErro => _erro != null;
  String? get mensagemErro => _erro?.mensagem;

  /// Carrega todas as credenciais
  Future<void> carregarCredenciais({
    String ordenarPor = 'dataCriacao',
    String ordem = 'desc',
  }) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await buscarUseCase(ordenarPor: ordenarPor, ordem: ordem);

    result.fold(
      (failure) {
        _erro = failure;
        _credenciais = [];
      },
      (credenciais) {
        _erro = null;
        _credenciais = credenciais;
      },
    );

    _carregando = false;
    notifyListeners();
  }

  /// Adiciona uma nova credencial
  Future<bool> adicionarCredencial(Credencial credencial) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await adicionarUseCase(credencial);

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
      await carregarCredenciais();
    }

    return sucesso;
  }

  /// Atualiza uma credencial existente
  Future<bool> atualizarCredencial(Credencial credencial) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await atualizarUseCase(credencial);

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
      await carregarCredenciais();
    }

    return sucesso;
  }

  /// Exclui uma credencial
  Future<bool> excluirCredencial(String id) async {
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
      _credencialSelecionada = null;
      await carregarCredenciais();
    }

    return sucesso;
  }

  /// Pesquisa credenciais por termo
  Future<void> pesquisarCredenciais(String termo) async {
    _termoPesquisa = termo;
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await pesquisarUseCase(termo);

    result.fold(
      (failure) {
        _erro = failure;
        _credenciais = [];
      },
      (credenciais) {
        _erro = null;
        _credenciais = credenciais;
      },
    );

    _carregando = false;
    notifyListeners();
  }

  /// Seleciona uma credencial
  Future<void> selecionarCredencial(String id) async {
    final result = await buscarPorIdUseCase(id);

    result.fold(
      (failure) {
        _erro = failure;
        _credencialSelecionada = null;
      },
      (credencial) {
        _erro = null;
        _credencialSelecionada = credencial;
      },
    );

    notifyListeners();
  }

  /// Limpa a credencial selecionada
  void limparSelecao() {
    _credencialSelecionada = null;
    notifyListeners();
  }

  /// Limpa o erro
  void limparErro() {
    _erro = null;
    notifyListeners();
  }

  /// Exporta todas as credenciais para JSON
  Future<String?> exportarCredenciais() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await exportarUseCase();

    final jsonBackup = result.fold(
      (failure) {
        _erro = failure;
        return null;
      },
      (jsonString) {
        _erro = null;
        return jsonString;
      },
    );

    _carregando = false;
    notifyListeners();

    return jsonBackup;
  }

  /// Importa credenciais de um JSON
  ///
  /// [jsonBackup] - String JSON contendo as credenciais
  /// [substituirExistentes] - Se true, substitui credenciais com mesmo ID
  ///
  /// Retorna o número de credenciais importadas ou null em caso de erro
  Future<int?> importarCredenciais(
    String jsonBackup, {
    bool substituirExistentes = false,
  }) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final result = await importarUseCase(
      jsonBackup,
      substituirExistentes: substituirExistentes,
    );

    final quantidadeImportada = result.fold(
      (failure) {
        _erro = failure;
        return null;
      },
      (quantidade) {
        _erro = null;
        return quantidade;
      },
    );

    _carregando = false;
    notifyListeners();

    // Recarrega as credenciais após importação bem-sucedida
    if (quantidadeImportada != null) {
      await carregarCredenciais();
    }

    return quantidadeImportada;
  }
}
