import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cofre_de_senhas/injection/dependency_injection.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_login.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_principal.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_detalhes_credencial.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_formulario_credencial.dart';
import 'package:cofre_de_senhas/services/database/i_database_service.dart';

void main() async {
  // Garante que os bindings do Flutter estão inicializados
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Configura todas as dependências da aplicação
    debugPrint('[MAIN] Configurando dependências...');
    await configurarDependencias();
    debugPrint('[MAIN] Dependências configuradas com sucesso!');

    // Inicializa o banco de dados aqui para garantir que esteja pronto
    debugPrint('[MAIN] Inicializando banco de dados...');
    await getIt<IDatabaseService>().inicializar();
    debugPrint('[MAIN] Banco de dados inicializado com sucesso!');

    runApp(const CofreDeSenhasApp());
  } catch (e, stackTrace) {
    debugPrint('Erro na inicialização: $e');
    debugPrint('Stack trace: $stackTrace');

    // Exibe erro na tela
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    'Erro ao inicializar o aplicativo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    e.toString(),
                    style: const TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CofreDeSenhasApp extends StatelessWidget {
  const CofreDeSenhasApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return MaterialApp(
      title: 'Cofre de Senhas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.notoSansTextTheme(textTheme),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.notoSansTextTheme(
          textTheme.apply(
            bodyColor: Colors.white,
            displayColor: Colors.white,
          ),
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,

      // Rotas nomeadas
      initialRoute: '/login', // Vai direto para login
      routes: {
        '/login': (context) => const TelaLogin(),
        '/principal': (context) => const TelaPrincipal(),
        '/formulario': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return TelaFormularioCredencial(
            credencialId: args is String ? args : null,
          );
        },
      },
      // Rota dinâmica para passar o ID da credencial
      onGenerateRoute: (settings) {
        if (settings.name == '/detalhes') {
          final credencialId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) =>
                TelaDetalhesCredencial(credencialId: credencialId),
            settings: settings,
          );
        }
        return null;
      },
    );
  }
}

/// Tela de configurações
class TelaConfiguracoes extends StatelessWidget {
  const TelaConfiguracoes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ajustes Gerais',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Outras configurações...
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              '⚠️ Importante: No navegador, faça backup regular!',
              style: TextStyle(
                fontSize: 16,
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Os dados podem ser perdidos se limpar o cache do navegador.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Lembrete de Backup',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '⚙️ Configure o lembrete para fazer backup dos seus dados.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Ação para configurar lembrete
              },
              child: const Text('Configurar Lembrete'),
            ),
          ],
        ),
      ),
    );
  }
}

// Timer para lembrar usuário de fazer backup a cada X dias
