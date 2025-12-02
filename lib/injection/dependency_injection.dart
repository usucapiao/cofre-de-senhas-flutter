import 'package:get_it/get_it.dart';

import 'package:cofre_de_senhas/services/database/i_database_service.dart';
import 'package:cofre_de_senhas/services/database/database_service_impl.dart';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';
import 'package:cofre_de_senhas/services/criptografia/criptografia_service_impl.dart';
import 'package:cofre_de_senhas/services/autenticacao/i_autenticacao_service.dart';
import 'package:cofre_de_senhas/services/autenticacao/autenticacao_service_impl.dart';

import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/domain/repositories/i_senha_mestra_repository.dart';
import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/data/repositories/credencial_repository_impl.dart';
import 'package:cofre_de_senhas/data/repositories/senha_mestra_repository_impl.dart';
import 'package:cofre_de_senhas/data/repositories/chave_ssh_repository_impl.dart';

import 'package:cofre_de_senhas/services/ssh/i_gerador_chaves_ssh_service.dart';
import 'package:cofre_de_senhas/services/ssh/gerador_chaves_ssh_service.dart';

import 'package:cofre_de_senhas/domain/usecases/credencial/adicionar_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/atualizar_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/excluir_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/buscar_credenciais_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/buscar_credencial_por_id_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/pesquisar_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/exportar_credenciais_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/importar_credenciais_usecase.dart';

import 'package:cofre_de_senhas/domain/usecases/chave_ssh/adicionar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/atualizar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/excluir_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/buscar_chaves_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/buscar_chave_ssh_por_id_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/pesquisar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/gerar_par_chaves_ssh_usecase.dart';

import 'package:cofre_de_senhas/domain/usecases/autenticacao/autenticar_usuario_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/autenticacao/criar_senha_mestra_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/autenticacao/alterar_senha_mestra_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/autenticacao/redefinir_senha_mestra_usecase.dart';

import 'package:cofre_de_senhas/presentation/controllers/login_controller.dart';
import 'package:cofre_de_senhas/presentation/controllers/credencial_controller.dart';
import 'package:cofre_de_senhas/presentation/controllers/chave_ssh_controller.dart';

final getIt = GetIt.instance;

Future<void> configurarDependencias() async {
  getIt.registerLazySingleton<IDatabaseService>(() => DatabaseServiceImpl());

  getIt.registerFactory<ICriptografiaService>(
    () => CriptografiaServiceImpl(chave: ''),
  );

  getIt.registerLazySingleton<IAutenticacaoService>(
    () => AutenticacaoServiceImpl(
      senhaRepository: getIt<ISenhaMestraRepository>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerLazySingleton<ISenhaMestraRepository>(
    () => SenhaMestraRepositoryImpl(databaseService: getIt<IDatabaseService>()),
  );

  getIt.registerLazySingleton<ICredencialRepository>(
    () => CredencialRepositoryImpl(
      databaseService: getIt<IDatabaseService>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerLazySingleton(
    () => AdicionarCredencialUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => AtualizarCredencialUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => ExcluirCredencialUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => BuscarCredenciaisUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => BuscarCredencialPorIdUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => PesquisarCredencialUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => ExportarCredenciaisUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => ImportarCredenciaisUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => AutenticarUsuarioUseCase(
      repository: getIt<ISenhaMestraRepository>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerLazySingleton(
    () => CriarSenhaMestraUseCase(
      repository: getIt<ISenhaMestraRepository>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerLazySingleton(
    () => AlterarSenhaMestraUseCase(
      repository: getIt<ISenhaMestraRepository>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerLazySingleton(
    () => RedefinirSenhaMestraUseCase(
      senhaMestraRepository: getIt<ISenhaMestraRepository>(),
      credencialRepository: getIt<ICredencialRepository>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerFactory(
    () => LoginController(
      autenticarUseCase: getIt<AutenticarUsuarioUseCase>(),
      criarSenhaMestraUseCase: getIt<CriarSenhaMestraUseCase>(),
      senhaRepository: getIt<ISenhaMestraRepository>(),
      autenticacaoService: getIt<IAutenticacaoService>(),
    ),
  );

  getIt.registerFactory(
    () => CredencialController(
      adicionarUseCase: getIt<AdicionarCredencialUseCase>(),
      atualizarUseCase: getIt<AtualizarCredencialUseCase>(),
      excluirUseCase: getIt<ExcluirCredencialUseCase>(),
      buscarUseCase: getIt<BuscarCredenciaisUseCase>(),
      buscarPorIdUseCase: getIt<BuscarCredencialPorIdUseCase>(),
      pesquisarUseCase: getIt<PesquisarCredencialUseCase>(),
      exportarUseCase: getIt<ExportarCredenciaisUseCase>(),
      importarUseCase: getIt<ImportarCredenciaisUseCase>(),
    ),
  );

  // --- Chaves SSH ---

  getIt.registerLazySingleton<IChaveSSHRepository>(
    () => ChaveSSHRepositoryImpl(
      databaseService: getIt<IDatabaseService>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerLazySingleton<IGeradorChavesSSHService>(
    () => GeradorChavesSSHService(),
  );

  getIt.registerLazySingleton(
    () => AdicionarChaveSSHUseCase(getIt<IChaveSSHRepository>()),
  );

  getIt.registerLazySingleton(
    () => AtualizarChaveSSHUseCase(getIt<IChaveSSHRepository>()),
  );

  getIt.registerLazySingleton(
    () => ExcluirChaveSSHUseCase(getIt<IChaveSSHRepository>()),
  );

  getIt.registerLazySingleton(
    () => BuscarChavesSSHUseCase(getIt<IChaveSSHRepository>()),
  );

  getIt.registerLazySingleton(
    () => BuscarChaveSSHPorIdUseCase(getIt<IChaveSSHRepository>()),
  );

  getIt.registerLazySingleton(
    () => PesquisarChaveSSHUseCase(getIt<IChaveSSHRepository>()),
  );

  getIt.registerLazySingleton(
    () => GerarParChavesSSHUseCase(getIt<IGeradorChavesSSHService>()),
  );

  getIt.registerFactory(
    () => ChaveSSHController(
      adicionarUseCase: getIt<AdicionarChaveSSHUseCase>(),
      atualizarUseCase: getIt<AtualizarChaveSSHUseCase>(),
      excluirUseCase: getIt<ExcluirChaveSSHUseCase>(),
      buscarUseCase: getIt<BuscarChavesSSHUseCase>(),
      buscarPorIdUseCase: getIt<BuscarChaveSSHPorIdUseCase>(),
      pesquisarUseCase: getIt<PesquisarChaveSSHUseCase>(),
      gerarChavesUseCase: getIt<GerarParChavesSSHUseCase>(),
    ),
  );
}

Future<void> limparDependencias() async {
  await getIt.reset();
}

void configurarCriptografia(String senhaMestra) {
  if (getIt.isRegistered<ICriptografiaService>()) {
    getIt.unregister<ICriptografiaService>();
  }
  getIt.registerFactory<ICriptografiaService>(
    () => CriptografiaServiceImpl(chave: senhaMestra),
  );
}
