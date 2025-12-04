import 'package:flutter/material.dart';
import 'package:cofre_de_senhas/injection/dependency_injection.dart';
import 'package:cofre_de_senhas/presentation/controllers/chave_ssh_controller.dart';
import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';

/// Tela de formulário para criação e edição de Chaves SSH.
///
/// Permite ao usuário inserir dados manualmente ou gerar um novo par de chaves.
class TelaFormularioChaveSSH extends StatefulWidget {
  final String? chaveId;

  const TelaFormularioChaveSSH({super.key, this.chaveId});

  @override
  State<TelaFormularioChaveSSH> createState() => _TelaFormularioChaveSSHState();
}

class _TelaFormularioChaveSSHState extends State<TelaFormularioChaveSSH> {
  late final ChaveSSHController _controller;
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _chavePublicaController = TextEditingController();
  final _chavePrivadaController = TextEditingController();

  bool _carregando = false;
  bool _gerandoChaves = false;

  bool get _isEdicao => widget.chaveId != null;

  @override
  void initState() {
    super.initState();
    _controller = getIt<ChaveSSHController>();

    if (_isEdicao) {
      _carregarChave();
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _chavePublicaController.dispose();
    _chavePrivadaController.dispose();
    super.dispose();
  }

  Future<void> _carregarChave() async {
    setState(() => _carregando = true);

    await _controller.carregarChaves();

    try {
      final chave = _controller.chaves.firstWhere(
        (c) => c.id == widget.chaveId,
      );

      _nomeController.text = chave.nome;
      _descricaoController.text = chave.descricao;
      _chavePublicaController.text = chave.chavePublica;
      _chavePrivadaController.text = chave.chavePrivada;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao carregar chave SSH')),
        );
        Navigator.pop(context);
      }
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  Future<void> _gerarChaves() async {
    setState(() => _gerandoChaves = true);

    try {
      final par = await _controller.gerarParChaves(
        comentario: _nomeController.text.trim(),
      );

      if (par != null) {
        _chavePublicaController.text = par.publicKey;
        _chavePrivadaController.text = par.privateKey;

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chaves geradas com sucesso!')),
          );
        }
      } else if (_controller.temErro) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text(_controller.mensagemErro ?? 'Erro ao gerar chaves')),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _gerandoChaves = false);
      }
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _carregando = true);

    try {
      bool sucesso;
      if (_isEdicao) {
        final chaveAtual = _controller.chaves.firstWhere(
          (c) => c.id == widget.chaveId,
        );

        final chaveAtualizada = chaveAtual.copyWith(
          nome: _nomeController.text.trim(),
          descricao: _descricaoController.text.trim(),
          chavePublica: _chavePublicaController.text.trim(),
          chavePrivada: _chavePrivadaController.text.trim(),
          dataModificacao: DateTime.now(),
        );

        sucesso = await _controller.atualizarChave(chaveAtualizada);
      } else {
        final novaChave = ChaveSSH.nova(
          nome: _nomeController.text.trim(),
          descricao: _descricaoController.text.trim(),
          chavePublica: _chavePublicaController.text.trim(),
          chavePrivada: _chavePrivadaController.text.trim(),
        );

        sucesso = await _controller.adicionarChave(novaChave);
      }

      if (mounted) {
        if (sucesso) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chave SSH salva com sucesso!')),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_controller.mensagemErro ?? 'Erro ao salvar chave'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdicao ? 'Editar Chave SSH' : 'Nova Chave SSH'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nomeController,
                      decoration: const InputDecoration(
                        labelText: 'Nome *',
                        hintText: 'Ex: Servidor AWS, GitLab Pessoal',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.label),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Informe um nome para a chave';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descricaoController,
                      decoration: const InputDecoration(
                        labelText: 'Descrição',
                        hintText: 'Notas adicionais...',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Par de Chaves',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _gerandoChaves ? null : _gerarChaves,
                          icon: _gerandoChaves
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.vpn_key),
                          label: const Text('Gerar Chaves'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _chavePublicaController,
                      decoration: const InputDecoration(
                        labelText: 'Chave Pública *',
                        hintText: 'ssh-rsa AAAAB3Nza...',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'A chave pública é obrigatória';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _chavePrivadaController,
                      decoration: const InputDecoration(
                        labelText: 'Chave Privada',
                        hintText: '-----BEGIN RSA PRIVATE KEY-----...',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 6,
                      style: const TextStyle(
                          fontFamily: 'monospace', fontSize: 12),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _salvar,
                        child: const Text(
                          'Salvar',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
