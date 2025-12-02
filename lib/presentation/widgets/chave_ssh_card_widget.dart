import 'package:flutter/material.dart';
import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';

class ChaveSSHCardWidget extends StatelessWidget {
  final ChaveSSH chave;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const ChaveSSHCardWidget({
    super.key,
    required this.chave,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blueGrey,
          child: const Icon(Icons.vpn_key, color: Colors.white),
        ),
        title: Text(
          chave.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              chave.descricao.isNotEmpty ? chave.descricao : 'Sem descrição',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Criada em: ${_formatDate(chave.dataCriacao)}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: onDelete != null
            ? IconButton(
                icon: Icon(
                  Icons.delete,
                  color: Theme.of(context).colorScheme.error,
                ),
                onPressed: onDelete,
                tooltip: 'Excluir',
              )
            : const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
