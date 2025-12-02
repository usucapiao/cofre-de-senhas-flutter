import 'package:equatable/equatable.dart';

class ParChavesSSH extends Equatable {
  final String publicKey;
  final String privateKey;

  const ParChavesSSH({
    required this.publicKey,
    required this.privateKey,
  });

  @override
  List<Object?> get props => [publicKey, privateKey];
}
