import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cofre_de_senhas/injection/dependency_injection.dart';
import 'package:cofre_de_senhas/presentation/controllers/credencial_controller.dart';
import 'package:cofre_de_senhas/presentation/controllers/chave_ssh_controller.dart';
import 'package:cofre_de_senhas/presentation/widgets/credencial_card_widget.dart';
import 'package:cofre_de_senhas/presentation/widgets/chave_ssh_card_widget.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_formulario_credencial.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_detalhes_credencial.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_formulario_chave_ssh.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_detalhes_chave_ssh.dart';
import 'package:cofre_de_senhas/core/utils/file_saver_stub.dart'
    if (dart.library.io) 'package:cofre_de_senhas/core/utils/file_saver_io.dart'
    if (dart.library.html) 'package:cofre_de_senhas/core/utils/file_saver_web.dart'
    as file_saver;

/// Enumeração para tipos de ordenação
enum TipoOrdenacao {
  nomeAZ('Nome (A-Z)', Icons.sort_by_alpha),
  nomeZA('Nome (Z-A)', Icons.sort_by_alpha),
  maisRecentes('Mais recentes', Icons.access_time),
  maisAntigas('Mais antigas', Icons.access_time),
  ultimasModificadas('Últimas modificadas', Icons.update);

  const TipoOrdenacao(this.label, this.icone);
  final String label;
  final IconData icone;
}

/// Tela principal que exibe a lista de credenciais
class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  late final CredencialController _credencialController;
  late final ChaveSSHController _chaveSSHController;
  final _buscaController = TextEditingController();
  bool _exibindoBusca = false;
  TipoOrdenacao _ordenacaoAtual = TipoOrdenacao.nomeAZ;
  int _indiceNavegacaoAtual = 0;

  @override
  void initState() {
    super.initState();
    _credencialController = getIt<CredencialController>();
    _chaveSSHController = getIt<ChaveSSHController>();

    _credencialController.addListener(_onControllerChanged);
    _chaveSSHController.addListener(_onControllerChanged);

    _carregarDados();
  }

  @override
  void dispose() {
    _credencialController.removeListener(_onControllerChanged);
    _chaveSSHController.removeListener(_onControllerChanged);
    _buscaController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  List<dynamic> get _credenciaisOrdenadas {
    final credenciais = List.of(_credencialController.credenciais);

    switch (_ordenacaoAtual) {
      case TipoOrdenacao.nomeAZ:
        credenciais.sort(
          (a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
        );
        break;
      case TipoOrdenacao.nomeZA:
        credenciais.sort(
          (a, b) => b.nome.toLowerCase().compareTo(a.nome.toLowerCase()),
        );
        break;
      case TipoOrdenacao.maisRecentes:
        credenciais.sort((a, b) => b.dataCriacao.compareTo(a.dataCriacao));
        break;
      case TipoOrdenacao.maisAntigas:
        credenciais.sort((a, b) => a.dataCriacao.compareTo(b.dataCriacao));
        break;
      case TipoOrdenacao.ultimasModificadas:
        credenciais.sort(
          (a, b) => b.dataModificacao.compareTo(a.dataModificacao),
        );
        break;
    }

    return credenciais;
  }

  List<dynamic> get _chavesSSHOrdenadas {
    final chaves = List.of(_chaveSSHController.chaves);
    // Aplica mesma lógica de ordenação ou simplificada
    chaves.sort(
      (a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
    );
    return chaves;
  }

  Future<void> _carregarDados() async {
    await _credencialController.carregarCredenciais();
    await _chaveSSHController.carregarChaves();
  }

  Future<void> _buscar(String termo) async {
    if (_indiceNavegacaoAtual == 0) {
      if (termo.isEmpty) {
        await _credencialController.carregarCredenciais();
      } else {
        await _credencialController.pesquisarCredenciais(termo);
      }
    } else {
      if (termo.isEmpty) {
        await _chaveSSHController.carregarChaves();
      } else {
        await _chaveSSHController.pesquisarChaves(termo);
      }
    }
  }

  void _alterarOrdenacao(TipoOrdenacao novaOrdenacao) {
    setState(() {
      _ordenacaoAtual = novaOrdenacao;
    });
  }

  void _exibirMenuOrdenacao() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(
                    Icons.sort,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Ordenar por',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ...TipoOrdenacao.values.map((tipo) {
              final selecionado = _ordenacaoAtual == tipo;
              return ListTile(
                leading: Icon(
                  tipo.icone,
                  color: selecionado
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                title: Text(
                  tipo.label,
                  style: TextStyle(
                    fontWeight: selecionado ? FontWeight.bold : null,
                    color: selecionado
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                ),
                trailing: selecionado
                    ? Icon(
                        Icons.check,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () {
                  _alterarOrdenacao(tipo);
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _toggleBusca() {
    setState(() {
      _exibindoBusca = !_exibindoBusca;
      if (!_exibindoBusca) {
        _buscaController.clear();
        _carregarDados();
      }
    });
  }

  Future<void> _confirmarExclusaoCredencial(String id) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: const Text(
          'Tem certeza que deseja excluir esta credencial? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmado == true && mounted) {
      await _credencialController.excluirCredencial(id);

      if (mounted && !_credencialController.temErro) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Credencial excluída com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _confirmarExclusaoChaveSSH(String id) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: const Text(
          'Tem certeza que deseja excluir esta chave SSH? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmado == true && mounted) {
      await _chaveSSHController.excluirChave(id);

      if (mounted && !_chaveSSHController.temErro) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Chave SSH excluída com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _logout() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair'),
        content: const Text('Deseja realmente sair?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );

    if (confirmado == true && mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  void _mostrarConfiguracoes() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configurações'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('Alterar Senha Mestra'),
              subtitle: const Text('Mude sua senha de acesso'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Funcionalidade em desenvolvimento'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Exportar Backup'),
              subtitle: const Text('Salve suas credenciais'),
              onTap: () {
                Navigator.pop(context);
                _exportarBackup();
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload),
              title: const Text('Importar Backup'),
              subtitle: const Text('Restaure suas credenciais'),
              onTap: () {
                Navigator.pop(context);
                _importarBackup();
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Sobre'),
              subtitle: const Text('Versão 1.0.0'),
              onTap: () {
                Navigator.pop(context);
                _mostrarSobre();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  void _mostrarSobre() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cofre de Senhas'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Versão 1.0.0', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text('Gerenciador seguro de senhas com:'),
            SizedBox(height: 8),
            Text('• Criptografia forte (AES-256)'),
            Text('• Armazenamento local'),
            Text('• Interface intuitiva'),
            Text('• Backup/Restauração'),
            SizedBox(height: 16),
            Text(
              '© 2025 - Todos os direitos reservados',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportarBackup() async {
    // Mostra diálogo de carregamento
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Exportando credenciais...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final jsonBackup = await _credencialController.exportarCredenciais();

      if (!mounted) return;
      Navigator.pop(context); // Fecha diálogo de carregamento

      if (jsonBackup == null) {
        if (_credencialController.temErro) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Erro ao exportar: ${_credencialController.mensagemErro}'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Cria arquivo e faz download
      final dataAtual = DateTime.now();
      final nomeArquivo =
          'cofre_backup_${dataAtual.year}-${dataAtual.month.toString().padLeft(2, '0')}-${dataAtual.day.toString().padLeft(2, '0')}.json';

      final path = await file_saver.saveFile(jsonBackup, nomeArquivo);

      if (!mounted) return;

      String mensagem = 'Backup exportado com sucesso!';
      if (path != null) {
        mensagem += ' Salvo em: $path';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensagem),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Fecha diálogo se ainda estiver aberto

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao exportar backup: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _importarBackup() async {
    try {
      // Abre seletor de arquivo
      final jsonBackup = await file_saver.pickFile();
      if (jsonBackup == null) return;

      // Pergunta se deve substituir credenciais existentes
      if (!mounted) return;

      final substituir = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Importar Backup'),
          content: const Text(
            'Deseja substituir as credenciais existentes?\n\n'
            '• SIM: Sobrescreve credenciais com mesmo ID\n'
            '• NÃO: Mantém credenciais existentes e adiciona apenas novas',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Não'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sim'),
            ),
          ],
        ),
      );

      if (substituir == null) return;

      // Mostra diálogo novamente
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Importando credenciais...'),
                ],
              ),
            ),
          ),
        ),
      );

      final quantidadeImportada =
          await _credencialController.importarCredenciais(
        jsonBackup,
        substituirExistentes: substituir,
      );

      if (!mounted) return;
      Navigator.pop(context); // Fecha diálogo de carregamento

      if (quantidadeImportada == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Erro ao importar: ${_credencialController.mensagemErro}'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$quantidadeImportada credencial(is) importada(s) com sucesso!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Fecha diálogo se ainda estiver aberto

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao importar backup: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // Remove o botão de voltar
        title: _exibindoBusca
            ? TextField(
                controller: _buscaController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: _indiceNavegacaoAtual == 0
                      ? 'Buscar credenciais...'
                      : 'Buscar chaves SSH...',
                  border: InputBorder.none,
                  hintStyle: const TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.white),
                onChanged: _buscar,
              )
            : Text(_indiceNavegacaoAtual == 0
                ? 'Minhas Credenciais'
                : 'Minhas Chaves SSH'),
        actions: [
          IconButton(
            icon: Icon(_exibindoBusca ? Icons.close : Icons.search),
            onPressed: _toggleBusca,
            tooltip: _exibindoBusca ? 'Fechar busca' : 'Buscar',
          ),
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _exibirMenuOrdenacao,
            tooltip: 'Ordenar',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _logout();
              } else if (value == 'exportar') {
                _exportarBackup();
              } else if (value == 'importar') {
                _importarBackup();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'exportar',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Exportar Backup'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'importar',
                child: Row(
                  children: [
                    Icon(Icons.upload),
                    SizedBox(width: 8),
                    Text('Importar Backup'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Sair'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _carregarDados,
        child: _buildBody(),
      ),
      floatingActionButton: _indiceNavegacaoAtual != 2
          ? FloatingActionButton(
              onPressed: () async {
                if (_indiceNavegacaoAtual == 0) {
                  await Navigator.of(context).pushNamed('/formulario');
                } else {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const TelaFormularioChaveSSH(),
                    ),
                  );
                }
                _carregarDados();
              },
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceNavegacaoAtual,
        onDestinationSelected: (index) {
          if (index == 2) {
            _mostrarConfiguracoes();
            return;
          }
          setState(() {
            _indiceNavegacaoAtual = index;
            _exibindoBusca = false;
            _buscaController.clear();
          });
          _carregarDados();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.lock_outlined),
            selectedIcon: Icon(Icons.lock),
            label: 'Senhas',
          ),
          NavigationDestination(
            icon: Icon(Icons.vpn_key_outlined),
            selectedIcon: Icon(Icons.vpn_key),
            label: 'Chaves SSH',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Configurações',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_indiceNavegacaoAtual == 0) {
      return _buildListaCredenciais();
    } else {
      return _buildListaChavesSSH();
    }
  }

  Widget _buildListaCredenciais() {
    if (_credencialController.carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_credencialController.temErro) {
      return _buildErro(_credencialController.mensagemErro,
          _credencialController.carregarCredenciais);
    }

    if (_credencialController.credenciais.isEmpty) {
      return _buildVazio(
        icone: Icons.lock_open,
        mensagem: _exibindoBusca
            ? 'Nenhuma credencial encontrada'
            : 'Nenhuma credencial cadastrada',
        submensagem: _exibindoBusca
            ? 'Tente buscar por outro termo'
            : 'Toque no botão + para adicionar sua primeira credencial',
      );
    }

    final credenciaisOrdenadas = _credenciaisOrdenadas;

    return Column(
      children: [
        _buildHeaderOrdenacao(
            credenciaisOrdenadas.length, 'credencial', 'credenciais'),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: credenciaisOrdenadas.length,
            itemBuilder: (context, index) {
              final credencial = credenciaisOrdenadas[index];
              return CredencialCardWidget(
                credencial: credencial,
                onTap: () async {
                  await Navigator.of(
                    context,
                  ).pushNamed('/detalhes', arguments: credencial.id);
                  _carregarDados();
                },
                onDelete: () => _confirmarExclusaoCredencial(credencial.id),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildListaChavesSSH() {
    if (_chaveSSHController.carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_chaveSSHController.temErro) {
      return _buildErro(
          _chaveSSHController.mensagemErro, _chaveSSHController.carregarChaves);
    }

    if (_chaveSSHController.chaves.isEmpty) {
      return _buildVazio(
        icone: Icons.vpn_key_off,
        mensagem: _exibindoBusca
            ? 'Nenhuma chave encontrada'
            : 'Nenhuma chave SSH cadastrada',
        submensagem: _exibindoBusca
            ? 'Tente buscar por outro termo'
            : 'Toque no botão + para adicionar sua primeira chave SSH',
      );
    }

    final chavesOrdenadas = _chavesSSHOrdenadas;

    return Column(
      children: [
        _buildHeaderOrdenacao(chavesOrdenadas.length, 'chave', 'chaves'),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: chavesOrdenadas.length,
            itemBuilder: (context, index) {
              final chave = chavesOrdenadas[index];
              return ChaveSSHCardWidget(
                chave: chave,
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => TelaDetalhesChaveSSH(chave: chave),
                    ),
                  );
                  _carregarDados();
                },
                onDelete: () => _confirmarExclusaoChaveSSH(chave.id),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildErro(String? mensagem, VoidCallback onRetry) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Erro ao carregar dados',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            mensagem ?? 'Erro desconhecido',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildVazio(
      {required IconData icone,
      required String mensagem,
      required String submensagem}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icone,
            size: 80,
            color: Theme.of(
              context,
            ).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 24),
          Text(
            mensagem,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            submensagem,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderOrdenacao(int quantidade, String singular, String plural) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Chip(
            avatar: Icon(
              _ordenacaoAtual.icone,
              size: 18,
              color: Theme.of(context).colorScheme.primary,
            ),
            label: Text(_ordenacaoAtual.label),
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
          const Spacer(),
          Text(
            '$quantidade ${quantidade == 1 ? singular : plural}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
          ),
        ],
      ),
    );
  }
}
