import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_formulario_chave_ssh.dart';

/// Tela de detalhes de uma Chave SSH.
///
/// Exibe as informações da chave e permite copiar as chaves pública/privada.
class TelaDetalhesChaveSSH extends StatelessWidget {
  final ChaveSSH chave;

  const TelaDetalhesChaveSSH({super.key, required this.chave});

  void _copiarParaAreaTransferencia(
      BuildContext context, String texto, String label) {
    Clipboard.setData(ClipboardData(text: texto));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copiada para a área de transferência!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(chave.nome),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      TelaFormularioChaveSSH(chaveId: chave.id),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(
              context,
              title: 'Descrição',
              content: chave.descricao.isNotEmpty
                  ? chave.descricao
                  : 'Sem descrição',
              icon: Icons.description,
            ),
            const SizedBox(height: 16),
            _buildKeyCard(
              context,
              title: 'Chave Pública',
              content: chave.chavePublica,
              isPrivate: false,
            ),
            const SizedBox(height: 16),
            _buildKeyCard(
              context,
              title: 'Chave Privada',
              content: chave.chavePrivada,
              isPrivate: true,
            ),
            const SizedBox(height: 16),
            Text(
              'Criada em: ${_formatDate(chave.dataCriacao)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            Text(
              'Última modificação: ${_formatDate(chave.dataModificacao)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required String content,
    required IconData icon,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).primaryColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(content),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyCard(
    BuildContext context, {
    required String title,
    required String content,
    required bool isPrivate,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () =>
                      _copiarParaAreaTransferencia(context, content, title),
                  tooltip: 'Copiar',
                ),
              ],
            ),
            const Divider(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Text(
                content.isNotEmpty ? content : 'Não disponível',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
                maxLines: isPrivate ? 8 : 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
