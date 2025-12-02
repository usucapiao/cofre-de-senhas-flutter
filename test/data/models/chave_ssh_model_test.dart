import 'package:flutter_test/flutter_test.dart';
import 'package:cofre_de_senhas/data/models/chave_ssh_model.dart';
import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';

void main() {
  final tData = DateTime(2025, 1, 1);
  final tChaveSSHModel = ChaveSSHModel(
    id: '1',
    nome: 'Teste',
    chavePublica: 'pub',
    chavePrivada: 'priv',
    descricao: 'desc',
    dataCriacao: tData,
    dataModificacao: tData,
  );

  final tChaveSSH = ChaveSSH(
    id: '1',
    nome: 'Teste',
    chavePublica: 'pub',
    chavePrivada: 'priv',
    descricao: 'desc',
    dataCriacao: tData,
    dataModificacao: tData,
  );

  group('ChaveSSHModel', () {
    test('should be a subclass of ChaveSSH entity', () async {
      expect(tChaveSSHModel, isA<ChaveSSH>());
    });

    test('fromEntity should return a valid model', () async {
      final result = ChaveSSHModel.fromEntity(tChaveSSH);
      expect(result, tChaveSSHModel);
    });

    test('toEntity should return a valid entity', () async {
      final result = tChaveSSHModel.toEntity();
      expect(result, tChaveSSH);
    });

    test('fromMap should return a valid model', () async {
      final Map<String, dynamic> jsonMap = {
        'id': '1',
        'nome': 'Teste',
        'chave_publica': 'pub',
        'chave_privada': 'priv',
        'descricao': 'desc',
        'data_criacao': tData.toIso8601String(),
        'data_modificacao': tData.toIso8601String(),
      };

      final result = ChaveSSHModel.fromMap(jsonMap);
      expect(result, tChaveSSHModel);
    });

    test('toMap should return a JSON map containing proper data', () async {
      final result = tChaveSSHModel.toMap();
      final expectedMap = {
        'id': '1',
        'nome': 'Teste',
        'chave_publica': 'pub',
        'chave_privada': 'priv',
        'descricao': 'desc',
        'data_criacao': tData.toIso8601String(),
        'data_modificacao': tData.toIso8601String(),
      };
      expect(result, expectedMap);
    });
  });
}
