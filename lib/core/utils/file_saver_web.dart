// Implementação web para salvar/carregar arquivos
// ignore: avoid_web_libraries_in_flutter
library;

// ignore: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:convert';

Future<String?> saveFile(String content, String filename) async {
  final bytes = utf8.encode(content);
  final blob = html.Blob([bytes]);
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.document.createElement('a') as html.AnchorElement
    ..href = url
    ..style.display = 'none'
    ..download = filename;
  html.document.body?.children.add(anchor);
  anchor.click();
  html.document.body?.children.remove(anchor);
  html.Url.revokeObjectUrl(url);
  return null; // Web gerencia o download, não temos o path
}

Future<String?> pickFile() async {
  final input = html.FileUploadInputElement()..accept = '.json';
  input.click();

  await input.onChange.first;

  final file = input.files?.first;
  if (file == null) return null;

  final reader = html.FileReader();
  reader.readAsText(file);
  await reader.onLoad.first;

  return reader.result as String;
}
