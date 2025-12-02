import 'package:cofre_de_senhas/services/database/i_database_service.dart';
import 'package:cofre_de_senhas/core/constants/database_constants.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';

/// Implementação do serviço de banco de dados usando Hive
/// Hive é um banco NoSQL que funciona em web, mobile e desktop
class DatabaseServiceImpl implements IDatabaseService {
  Box? _credenciaisBox;
  Box? _senhaMestraBox;
  Box? _chavesSSHBox;
  bool _initialized = false;

  static const String _credenciaisBoxName = 'credenciais';
  static const String _senhaMestraBoxName = 'senha_mestra';
  static const String _chavesSSHBoxName = 'chaves_ssh';

  @override
  Future<void> inicializar() async {
    if (_initialized) {
      debugPrint('[DATABASE] Já inicializado, pulando...');
      return;
    }

    try {
      debugPrint('[DATABASE] Inicializando Hive...');

      // Inicializa o Hive com path específico para web
      if (kIsWeb) {
        debugPrint('[DATABASE] Modo WEB - usando IndexedDB para persistência');
        // No web, Hive.initFlutter() usa automaticamente IndexedDB
        // que persiste os dados no navegador.
        //
        // FIX (02/12/2025): Anteriormente, estava sendo passado 'cofre_senhas_db'
        // como argumento. Isso causava erro na persistência web, pois o Hive
        // no navegador não utiliza caminhos de diretório da mesma forma que
        // no desktop/mobile. A chamada deve ser sem argumentos para usar
        // o padrão do IndexedDB corretamente.
        await Hive.initFlutter();
      } else {
        debugPrint('[DATABASE] Modo DESKTOP/MOBILE - usando arquivos locais');
        await Hive.initFlutter();
      }
      debugPrint('[DATABASE] Hive inicializado!');

      // Abre as boxes (tabelas) - essas boxes persistem automaticamente
      debugPrint('[DATABASE] Abrindo boxes persistentes...');
      _credenciaisBox = await Hive.openBox(_credenciaisBoxName);
      _senhaMestraBox = await Hive.openBox(_senhaMestraBoxName);
      _chavesSSHBox = await Hive.openBox(_chavesSSHBoxName);

      _initialized = true;
      debugPrint(
        '[DATABASE] ✅ Banco Hive pronto! (${kIsWeb ? "WEB" : "DESKTOP"})',
      );
      debugPrint(
        '[DATABASE] - Credenciais: ${_credenciaisBox!.length} registros',
      );
      debugPrint(
        '[DATABASE] - Senha Mestra: ${_senhaMestraBox!.length} registros',
      );
      debugPrint(
        '[DATABASE] - Chaves SSH: ${_chavesSSHBox!.length} registros',
      );
      debugPrint(
        '[DATABASE] 💾 Dados persistem em: ${kIsWeb ? "IndexedDB do navegador" : "Arquivos locais"}',
      );
    } catch (e, stackTrace) {
      debugPrint('[DATABASE] ❌ ERRO ao inicializar: $e');
      debugPrint('[DATABASE] Stack: $stackTrace');
      rethrow;
    }
  }

  @override
  Future<void> fecharConexoes() async {
    debugPrint('[DATABASE] Fechando boxes...');
    await _credenciaisBox?.close();
    await _senhaMestraBox?.close();
    await _chavesSSHBox?.close();
    _initialized = false;
    debugPrint('[DATABASE] Conexões fechadas!');
  }

  /// Obtém a box apropriada baseado no nome da tabela
  Box _getBox(String tabela) {
    if (tabela == DatabaseConstants.tabelaCredenciais) {
      if (_credenciaisBox == null || !_credenciaisBox!.isOpen) {
        throw StateError('Box de credenciais não está aberta');
      }
      return _credenciaisBox!;
    } else if (tabela == DatabaseConstants.tabelaSenhaMestra) {
      if (_senhaMestraBox == null || !_senhaMestraBox!.isOpen) {
        throw StateError('Box de senha mestra não está aberta');
      }
      return _senhaMestraBox!;
    } else if (tabela == DatabaseConstants.tabelaChavesSSH) {
      if (_chavesSSHBox == null || !_chavesSSHBox!.isOpen) {
        throw StateError('Box de chaves SSH não está aberta');
      }
      return _chavesSSHBox!;
    } else {
      throw ArgumentError('Tabela desconhecida: $tabela');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> consultar(String query) async {
    try {
      debugPrint('[DATABASE] Consulta: $query');

      // Parse simples de query SQL para Hive
      final upper = query.toUpperCase();

      // Tratamento explícito para DELETE (bugfix): anteriormente o DELETE
      // estava sendo verificado dentro do bloco de SELECT e, por isso,
      // consultas do tipo 'DELETE FROM ...' não eram executadas.
      if (upper.contains('DELETE')) {
        // Extrai o nome da tabela
        String tabela;
        if (upper.contains(DatabaseConstants.tabelaCredenciais.toUpperCase())) {
          tabela = DatabaseConstants.tabelaCredenciais;
        } else if (upper
            .contains(DatabaseConstants.tabelaSenhaMestra.toUpperCase())) {
          tabela = DatabaseConstants.tabelaSenhaMestra;
        } else if (upper
            .contains(DatabaseConstants.tabelaChavesSSH.toUpperCase())) {
          tabela = DatabaseConstants.tabelaChavesSSH;
        } else {
          return [];
        }

        final box = _getBox(tabela);
        await box.clear();
        debugPrint(
            '[DATABASE] ✅ Todos os registros de $tabela foram removidos (clear)');
        return [];
      }

      // Se for SELECT, processa leitura/filtragem
      if (upper.contains('SELECT')) {
        // Extrai o nome da tabela
        String tabela;
        if (upper.contains(DatabaseConstants.tabelaCredenciais.toUpperCase())) {
          tabela = DatabaseConstants.tabelaCredenciais;
        } else if (upper
            .contains(DatabaseConstants.tabelaSenhaMestra.toUpperCase())) {
          tabela = DatabaseConstants.tabelaSenhaMestra;
        } else if (upper
            .contains(DatabaseConstants.tabelaChavesSSH.toUpperCase())) {
          tabela = DatabaseConstants.tabelaChavesSSH;
        } else {
          return [];
        }

        final box = _getBox(tabela);

        // Se for COUNT
        if (upper.contains('COUNT')) {
          return [
            {'total': box.length},
          ];
        }

        // SELECT normal - retorna todos os registros aplicando WHERE/LIMIT
        final resultados = <Map<String, dynamic>>[];
        for (var key in box.keys) {
          final value = box.get(key);
          if (value is Map) {
            final registro = Map<String, dynamic>.from(value);

            // Aplica filtros WHERE se existirem
            final atende = _atendeCondicaoWhere(query, registro);

            if (atende) {
              resultados.add(registro);
            }
          }
        }

        // Se tem LIMIT 1, retorna só o primeiro
        if (upper.contains('LIMIT 1') && resultados.isNotEmpty) {
          return [resultados.first];
        }

        debugPrint('[DATABASE] Retornando ${resultados.length} registros');
        return resultados;
      }

      return [];
    } catch (e) {
      debugPrint('[DATABASE] Erro na consulta: $e');
      rethrow;
    }
  }

  @override
  Future<int> inserir(String tabela, Map<String, dynamic> dados) async {
    try {
      debugPrint('[DATABASE] Inserindo em $tabela: $dados');

      final box = _getBox(tabela);

      // Para senha mestra, usa autoincrement
      if (tabela == DatabaseConstants.tabelaSenhaMestra) {
        final nextId = box.length + 1;
        dados['id'] = nextId;
        await box.put(nextId, dados);
        await box.flush(); // Força gravação no disco/IndexedDB
        debugPrint('[DATABASE] ✅ Inserido com ID: $nextId (PERSISTIDO)');
        return nextId;
      }

      // Para credenciais, usa o ID fornecido
      final id = dados['id'] as String;
      await box.put(id, dados);
      await box.flush(); // Força gravação no disco/IndexedDB
      debugPrint('[DATABASE] ✅ Inserido com ID: $id (PERSISTIDO)');
      return 1; // Retorna 1 indicando sucesso
    } catch (e) {
      debugPrint('[DATABASE] ❌ Erro ao inserir: $e');
      rethrow;
    }
  }

  @override
  Future<int> atualizar(
    String tabela,
    Map<String, dynamic> dados,
    String where,
  ) async {
    try {
      debugPrint('[DATABASE] Atualizando $tabela onde $where: $dados');

      final box = _getBox(tabela);

      // Extrai o valor da condição WHERE
      final whereParts = where.split('=');
      if (whereParts.length != 2) {
        throw ArgumentError('WHERE clause inválido: $where');
      }

      final whereValue = whereParts[1].trim().replaceAll("'", "");

      // Para senha mestra, usa ID numérico
      if (tabela == DatabaseConstants.tabelaSenhaMestra) {
        final id = int.tryParse(whereValue) ?? 1;
        final existing = box.get(id);
        if (existing != null) {
          final updated = Map<String, dynamic>.from(existing as Map);
          updated.addAll(dados);
          await box.put(id, updated);
          await box.flush(); // Força gravação
          debugPrint('[DATABASE] ✅ Atualizado registro ID: $id (PERSISTIDO)');
          return 1;
        }
        return 0;
      }

      // Para credenciais, usa ID string
      final existing = box.get(whereValue);
      if (existing != null) {
        final updated = Map<String, dynamic>.from(existing as Map);
        updated.addAll(dados);
        await box.put(whereValue, updated);
        await box.flush(); // Força gravação
        debugPrint(
          '[DATABASE] ✅ Atualizado registro ID: $whereValue (PERSISTIDO)',
        );
        return 1;
      }

      return 0;
    } catch (e) {
      debugPrint('[DATABASE] ❌ Erro ao atualizar: $e');
      rethrow;
    }
  }

  @override
  Future<int> excluir(String tabela, String where) async {
    try {
      debugPrint('[DATABASE] Excluindo de $tabela onde $where');

      final box = _getBox(tabela);

      // Extrai o valor da condição WHERE
      final whereParts = where.split('=');
      if (whereParts.length != 2) {
        throw ArgumentError('WHERE clause inválido: $where');
      }

      final whereValue = whereParts[1].trim().replaceAll("'", "");

      // Para senha mestra, usa ID numérico
      if (tabela == DatabaseConstants.tabelaSenhaMestra) {
        final id = int.tryParse(whereValue) ?? 1;
        await box.delete(id);
        debugPrint('[DATABASE] ✅ Excluído registro ID: $id');
        return 1;
      }

      // Para credenciais, usa ID string
      await box.delete(whereValue);
      debugPrint('[DATABASE] ✅ Excluído registro ID: $whereValue');
      return 1;
    } catch (e) {
      debugPrint('[DATABASE] ❌ Erro ao excluir: $e');
      rethrow;
    }
  }

  /// Verifica se um registro atende às condições WHERE da query SQL
  bool _atendeCondicaoWhere(String query, Map<String, dynamic> registro) {
    // Se não tem WHERE, retorna todos
    if (!query.toUpperCase().contains('WHERE')) {
      return true;
    }

    // Extrai a parte WHERE da query (entre WHERE e ORDER BY/LIMIT/fim)
    final queryUpper = query.toUpperCase();
    final whereIndex = queryUpper.indexOf('WHERE');
    if (whereIndex == -1) return true;

    var whereClause = query.substring(whereIndex + 5); // Pula "WHERE"

    // Remove tudo após ORDER BY ou LIMIT
    if (queryUpper.contains('ORDER BY')) {
      final orderIndex = queryUpper.indexOf('ORDER BY', whereIndex);
      whereClause = query.substring(whereIndex + 5, orderIndex);
    } else if (queryUpper.contains('LIMIT')) {
      final limitIndex = queryUpper.indexOf('LIMIT', whereIndex);
      whereClause = query.substring(whereIndex + 5, limitIndex);
    }

    whereClause = whereClause.trim();

    // Processa condições com OR (pesquisa)
    if (whereClause.toUpperCase().contains(' OR ')) {
      final condicoes = whereClause.split(
        RegExp(r'\s+OR\s+', caseSensitive: false),
      );

      for (final condicao in condicoes) {
        if (_avaliaCondicaoSimples(condicao.trim(), registro)) {
          return true; // Qualquer condição verdadeira (OR)
        }
      }
      return false;
    }

    // Processa condições com AND (filtros exatos)
    if (whereClause.toUpperCase().contains(' AND ')) {
      final condicoes = whereClause.split(
        RegExp(r'\s+AND\s+', caseSensitive: false),
      );

      for (final condicao in condicoes) {
        if (!_avaliaCondicaoSimples(condicao.trim(), registro)) {
          return false; // Todas precisam ser verdadeiras (AND)
        }
      }
      return true;
    }

    // Condição única
    return _avaliaCondicaoSimples(whereClause, registro);
  }

  /// Avalia uma condição simples (campo operador valor)
  bool _avaliaCondicaoSimples(String condicao, Map<String, dynamic> registro) {
    // Suporta = e LIKE
    if (condicao.contains('LIKE')) {
      // Exemplo: LOWER(nome) LIKE '%amazon%'
      final likePattern = RegExp(
        r'LOWER\((\w+)\)\s+LIKE\s+(.+)',
        caseSensitive: false,
      );
      final likeMatch = likePattern.firstMatch(condicao);

      if (likeMatch != null) {
        final campo = likeMatch.group(1);
        var valorComAspas = likeMatch.group(2) ?? '';

        // Remove aspas simples, duplas e percentuais
        valorComAspas = valorComAspas
            .replaceAll("'", '')
            .replaceAll('"', '')
            .replaceAll('%', '');
        final valor = valorComAspas.toLowerCase().trim();

        if (campo == null || valor.isEmpty) return false;

        final valorCampo = registro[campo]?.toString().toLowerCase() ?? '';
        return valorCampo.contains(valor);
      }
    }

    // Operador =
    if (condicao.contains('=')) {
      // Exemplo: id = 'abc123'
      final equalPattern = RegExp(r'(\w+)\s*=\s*(.+)');
      final equalMatch = equalPattern.firstMatch(condicao);

      if (equalMatch != null) {
        final campo = equalMatch.group(1);
        var valorComAspas = equalMatch.group(2) ?? '';

        // Remove aspas simples e duplas
        valorComAspas = valorComAspas.replaceAll("'", '').replaceAll('"', '');
        final valor = valorComAspas.trim();

        if (campo == null || valor.isEmpty) return false;

        final valorCampo = registro[campo]?.toString() ?? '';
        return valorCampo == valor;
      }
    }

    return false;
  }
}
