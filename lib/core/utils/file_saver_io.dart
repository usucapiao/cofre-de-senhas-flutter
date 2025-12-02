import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Salva o conteúdo em um arquivo
/// Tenta usar diálogo nativo se disponível, senão salva em Downloads
Future<String?> saveFile(String content, String filename) async {
  try {
    // Tenta usar o diálogo nativo de salvar
    String? outputFile = await FilePicker.platform.saveFile(
      dialogTitle: 'Salvar Backup',
      fileName: filename,
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    // Se o usuário cancelou o diálogo
    if (outputFile == null) {
      // Se for desktop, o usuário cancelou explicitamente
      if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
        return null;
      }
      // Se não suportado (ex: mobile), continua para salvar automático
    } else {
      // Salva no caminho escolhido
      final file = File(outputFile);
      await file.writeAsString(content);
      return outputFile;
    }

    // Fallback: Salvar automaticamente em Downloads/Documentos
    Directory? directory;
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      try {
        directory = await getDownloadsDirectory();
      } catch (e) {
        debugPrint('Erro ao obter diretório de downloads: $e');
      }
    }

    if (directory == null) {
      directory = await getApplicationDocumentsDirectory();
    }

    final path = '${directory.path}${Platform.pathSeparator}$filename';
    final file = File(path);

    await file.writeAsString(content);
    debugPrint('Arquivo salvo automaticamente em: $path');

    return path;
  } catch (e) {
    debugPrint('Erro ao salvar arquivo: $e');
    throw Exception('Não foi possível salvar o arquivo: $e');
  }
}

/// Seleciona um arquivo JSON para importação
Future<String?> pickFile() async {
  try {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      return await file.readAsString();
    }
    return null;
  } catch (e) {
    debugPrint('Erro ao selecionar arquivo: $e');
    return null;
  }
}
