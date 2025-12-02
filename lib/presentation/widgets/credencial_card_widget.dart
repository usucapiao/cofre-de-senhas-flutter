import 'package:flutter/material.dart';
import 'package:cofre_de_senhas/domain/entities/credencial.dart';

class CredencialCardWidget extends StatelessWidget {
  final Credencial credencial;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const CredencialCardWidget({
    super.key,
    required this.credencial,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            credencial.nome.isNotEmpty ? credencial.nome[0].toUpperCase() : '?',
          ),
        ),
        title: Text(
          credencial.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(credencial.login),
            if (credencial.temEmail)
              Text(
                credencial.email,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
          ],
        ),
        trailing: onDelete != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.delete,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: onDelete,
                    tooltip: 'Excluir',
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16),
                ],
              )
            : const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
