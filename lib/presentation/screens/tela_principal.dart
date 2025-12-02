import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cofre_de_senhas/injection/dependency_injection.dart';
import 'package:cofre_de_senhas/presentation/controllers/credencial_controller.dart';
import 'package:cofre_de_senhas/presentation/widgets/credencial_card_widget.dart';
import 'package:cofre_de_senhas/core/utils/file_saver_stub.dart'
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
  late final CredencialController _controller;
  final _buscaController = TextEditingController();
  bool _exibindoBusca = false;
  TipoOrdenacao _ordenacaoAtual = TipoOrdenacao.nomeAZ;
  int _indiceNavegacaoAtual = 0;

  @override
  void initState() {
    super.initState();
    _controller = getIt<CredencialController>();
    _controller.addListener(_onControllerChanged);
    _carregarCredenciais();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _buscaController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  List<dynamic> get _credenciaisOrdenadas {
    final credenciais = List.of(_controller.credenciais);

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

  Future<void> _carregarCredenciais() async {
    await _controller.carregarCredenciais();
  }

  Future<void> _buscarCredenciais(String termo) async {
    if (termo.isEmpty) {
      await _controller.carregarCredenciais();
    } else {
      await _controller.pesquisarCredenciais(termo);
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
        _carregarCredenciais();
      }
    });
  }

  Future<void> _confirmarExclusao(String id) async {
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
      await _controller.excluirCredencial(id);

      if (mounted && !_controller.temErro) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Credencial excluída com sucesso!'),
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
    // Verifica se está na web
    if (!kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Backup/Restauração disponível apenas na versão web por enquanto',
          ),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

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
      final jsonBackup = await _controller.exportarCredenciais();

      if (!mounted) return;
      Navigator.pop(context); // Fecha diálogo de carregamento

      if (jsonBackup == null) {
        if (_controller.temErro) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao exportar: ${_controller.mensagemErro}'),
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

      file_saver.saveFile(jsonBackup, nomeArquivo);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Backup exportado com sucesso!'),
          backgroundColor: Colors.green,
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
    // Verifica se está na web
    if (!kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Backup/Restauração disponível apenas na versão web por enquanto',
          ),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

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

      final quantidadeImportada = await _controller.importarCredenciais(
        jsonBackup,
        substituirExistentes: substituir,
      );

      if (!mounted) return;
      Navigator.pop(context); // Fecha diálogo de carregamento

      if (quantidadeImportada == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao importar: ${_controller.mensagemErro}'),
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
                decoration: const InputDecoration(
                  hintText: 'Buscar credenciais...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.white),
                onChanged: _buscarCredenciais,
              )
            : const Text('Minhas Credenciais'),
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
        onRefresh: _carregarCredenciais,
        child: _buildBody(),
      ),
      floatingActionButton: _indiceNavegacaoAtual == 0
          ? FloatingActionButton(
              onPressed: () async {
                await Navigator.of(context).pushNamed('/formulario');
                _carregarCredenciais();
              },
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceNavegacaoAtual,
        onDestinationSelected: (index) {
          setState(() {
            _indiceNavegacaoAtual = index;
          });

          // Navega para a tela correspondente
          if (index == 1) {
            // Adicionar credencial
            Navigator.of(context).pushNamed('/formulario').then((_) {
              _carregarCredenciais();
              setState(() {
                _indiceNavegacaoAtual = 0;
              });
            });
          } else if (index == 2) {
            // Configurações - mostrar dialog por enquanto
            _mostrarConfiguracoes();
            // Volta para o índice 0
            Future.delayed(const Duration(milliseconds: 100), () {
              if (mounted) {
                setState(() {
                  _indiceNavegacaoAtual = 0;
                });
              }
            });
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.lock_outlined),
            selectedIcon: Icon(Icons.lock),
            label: 'Credenciais',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Adicionar',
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
    if (_controller.carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_controller.temErro) {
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
              'Erro ao carregar credenciais',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _controller.mensagemErro ?? 'Erro desconhecido',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _carregarCredenciais,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    if (_controller.credenciais.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_open,
              size: 80,
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            Text(
              _exibindoBusca
                  ? 'Nenhuma credencial encontrada'
                  : 'Nenhuma credencial cadastrada',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _exibindoBusca
                  ? 'Tente buscar por outro termo'
                  : 'Toque no botão + para adicionar sua primeira credencial',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final credenciaisOrdenadas = _credenciaisOrdenadas;

    return Column(
      children: [
        // Chip indicador de ordenação e quantidade
        Container(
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
                '${credenciaisOrdenadas.length} ${credenciaisOrdenadas.length == 1 ? 'credencial' : 'credenciais'}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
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
                  _carregarCredenciais();
                },
                onDelete: () => _confirmarExclusao(credencial.id),
              );
            },
          ),
        ),
      ],
    );
  }
}
