import 'dart:convert';
import 'dart:typed_data';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:crypto/crypto.dart';

/// Implementação do serviço de criptografia usando AES e SHA-256.
///
/// Utiliza a biblioteca `encrypt` para operações de criptografia simétrica.
/// A chave mestra é derivada usando SHA-256 para garantir 32 bytes.
class CriptografiaServiceImpl implements ICriptografiaService {
  late final encrypt.Key _key;
  late final encrypt.IV _iv;
  late final encrypt.Encrypter _encrypter;

  /// Inicializa o serviço com a chave mestra fornecida.
  ///
  /// A chave é processada via SHA-256 para criar uma chave AES válida.
  CriptografiaServiceImpl({required String chave}) {
    // Gera uma chave de 256 bits (32 bytes) a partir da chave fornecida
    final keyBytes = sha256.convert(utf8.encode(chave)).bytes;
    _key = encrypt.Key(Uint8List.fromList(keyBytes));

    // IV fixo de 16 bytes (para simplificar - em produção, considere usar IV aleatório)
    _iv = encrypt.IV.fromLength(16);

    // Configura o encriptador com AES em modo CBC
    _encrypter = encrypt.Encrypter(
      encrypt.AES(_key, mode: encrypt.AESMode.cbc),
    );
  }

  /// Criptografa um texto plano.
  ///
  /// Retorna o texto cifrado em formato Base64.
  @override
  String criptografar(String texto) {
    try {
      final encrypted = _encrypter.encrypt(texto, iv: _iv);
      return encrypted.base64;
    } catch (e) {
      throw Exception('Erro ao criptografar: $e');
    }
  }

  /// Descriptografa um texto cifrado em Base64.
  ///
  /// Retorna o texto plano original.
  @override
  String descriptografar(String textoCriptografado) {
    try {
      final encrypted = encrypt.Encrypted.fromBase64(textoCriptografado);
      return _encrypter.decrypt(encrypted, iv: _iv);
    } catch (e) {
      throw Exception('Erro ao descriptografar: $e');
    }
  }

  /// Gera um hash SHA-256 do texto fornecido.
  @override
  String gerarHash(String texto) {
    try {
      // Gera hash SHA-256
      final bytes = utf8.encode(texto);
      final digest = sha256.convert(bytes);
      return digest.toString();
    } catch (e) {
      throw Exception('Erro ao gerar hash: $e');
    }
  }

  @override
  bool verificarHash(String texto, String hash) {
    try {
      final hashGerado = gerarHash(texto);
      return hashGerado == hash;
    } catch (e) {
      return false;
    }
  }
}
