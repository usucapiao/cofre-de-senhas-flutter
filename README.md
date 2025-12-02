# 🔐 Cofre de Senhas

Um gerenciador de senhas seguro e multiplataforma desenvolvido em Flutter, que permite armazenar credenciais de forma criptografada com proteção por senha mestra.

## 📋 Sumário

- [Sobre o Projeto](#sobre-o-projeto)
- [Funcionalidades](#funcionalidades)
- [Tecnologias Utilizadas](#tecnologias-utilizadas)
- [Arquitetura](#arquitetura)
- [Estrutura do Projeto](#estrutura-do-projeto)
- [Documentação das Classes](#documentação-das-classes)
- [Como Executar](#como-executar)
- [Testes](#testes)

## 📖 Sobre o Projeto

O **Cofre de Senhas** é uma aplicação segura para gerenciamento de credenciais que funciona em múltiplas plataformas (Android, iOS, Web, Windows, macOS e Linux). O projeto foi desenvolvido seguindo os princípios da Clean Architecture e SOLID, garantindo código limpo, testável e manutenível.

### Características Principais

- 🔒 **Criptografia forte**: Todas as senhas são criptografadas usando AES-256
- 🔑 **Senha Mestra**: Proteção adicional com senha mestra criptografada
- 💾 **Armazenamento local**: Dados armazenados localmente usando Hive (NoSQL)
- 🔍 **Busca inteligente**: Pesquisa rápida por nome, login ou e-mail
- 📤 **Importação/Exportação**: Backup e restauração de credenciais
- 🎨 **Interface moderna**: Design limpo e intuitivo
- 🌐 **Multiplataforma**: Funciona em todas as plataformas suportadas pelo Flutter

## ✨ Funcionalidades

### Gerenciamento de Credenciais
- ✅ Adicionar novas credenciais
- ✅ Editar credenciais existentes
- ✅ Excluir credenciais
- ✅ Visualizar detalhes das credenciais
- ✅ Pesquisar credenciais por nome, login ou e-mail
- ✅ Copiar senha para área de transferência

### Segurança
- ✅ Autenticação com senha mestra
- ✅ Criptografia AES-256 para senhas
- ✅ Hash seguro (SHA-256) para senha mestra
- ✅ Bloqueio automático por inatividade
- ✅ Proteção contra tentativas de login com falha

### Backup
- ✅ Exportar credenciais para arquivo JSON
- ✅ Importar credenciais de backup

## 🛠 Tecnologias Utilizadas

### Framework e Linguagem
- **Flutter** 3.4.0+
- **Dart** 3.4.0+

### Principais Dependências

#### Criptografia e Segurança
- `encrypt` ^5.0.3 - Criptografia AES-256
- `crypto` ^3.0.3 - Funções criptográficas (hash SHA-256)

#### Banco de Dados
- `hive` ^2.2.3 - Banco de dados NoSQL local
- `hive_flutter` ^1.1.0 - Integração do Hive com Flutter
- `path_provider` ^2.1.1 - Gerenciamento de caminhos de arquivos

#### Arquitetura e Padrões
- `get_it` ^7.6.4 - Injeção de dependências
- `dartz` ^0.10.1 - Programação funcional (Either, Option)
- `equatable` ^2.0.5 - Comparação de valores

#### UI/UX
- `google_fonts` ^6.2.1 - Fontes do Google
- `cupertino_icons` ^1.0.8 - Ícones do iOS
- `file_picker` ^10.3.7 - Seleção de arquivos

#### Testes
- `flutter_test` - Framework de testes do Flutter
- `mocktail` ^1.0.0 - Mocks para testes

## 🏗 Arquitetura

O projeto segue os princípios da **Clean Architecture** combinada com **Domain-Driven Design (DDD)**, organizando o código em camadas bem definidas:

### Camadas da Arquitetura

```
┌─────────────────────────────────────────┐
│         Presentation Layer              │
│  (UI, Controllers, Widgets, Screens)    │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│          Domain Layer                   │
│  (Entities, UseCases, Repositories)     │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│           Data Layer                    │
│  (Models, Repository Implementations)   │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│         Services Layer                  │
│  (Database, Encryption, Authentication) │
└─────────────────────────────────────────┘
```

### Princípios Aplicados

1. **Separation of Concerns**: Cada camada tem uma responsabilidade específica
2. **Dependency Inversion**: Camadas superiores dependem de abstrações, não de implementações
3. **Single Responsibility**: Cada classe tem uma única responsabilidade
4. **Interface Segregation**: Interfaces específicas para cada contexto
5. **Open/Closed**: Aberto para extensão, fechado para modificação

### Fluxo de Dados

1. **Presentation → Domain**: A UI chama os UseCases
2. **Domain → Data**: Os UseCases utilizam os Repositories (interface)
3. **Data → Services**: Os Repositories usam os Services para operações específicas
4. **Services → External**: Services interagem com APIs externas (Hive, Encrypt, etc.)

### Programação Funcional

O projeto utiliza o pacote `dartz` para programação funcional:

- **Either<Failure, Success>**: Tratamento de erros de forma funcional
  - `Left`: Representa uma falha/erro
  - `Right`: Representa um sucesso/valor válido
- **Imutabilidade**: Entidades são imutáveis (copyWith em vez de setters)
- **Pure Functions**: UseCases são funções puras que não causam efeitos colaterais

## 📁 Estrutura do Projeto

```
lib/
├── core/                          # Código compartilhado
│   ├── constants/                 # Constantes da aplicação
│   ├── errors/                    # Classes de erro personalizadas
│   │   └── failures.dart          # Hierarquia de falhas
│   ├── theme/                     # Tema e estilos
│   └── utils/                     # Utilitários gerais
│
├── data/                          # Camada de Dados
│   ├── models/                    # Modelos de dados (toJson/fromJson)
│   │   ├── credencial_model.dart
│   │   └── senha_mestra_model.dart
│   └── repositories/              # Implementações de repositórios
│       ├── credencial_repository_impl.dart
│       └── senha_mestra_repository_impl.dart
│
├── domain/                        # Camada de Domínio
│   ├── entities/                  # Entidades de negócio
│   │   ├── credencial.dart
│   │   └── senha_mestra.dart
│   ├── repositories/              # Interfaces de repositórios
│   │   ├── i_credencial_repository.dart
│   │   └── i_senha_mestra_repository.dart
│   └── usecases/                  # Casos de uso (lógica de negócio)
│       ├── autenticacao/
│       │   ├── autenticar_usuario_usecase.dart
│       │   ├── criar_senha_mestra_usecase.dart
│       │   ├── alterar_senha_mestra_usecase.dart
│       │   ├── redefinir_senha_mestra_usecase.dart
│       │   └── verificar_primeira_configuracao_usecase.dart
│       └── credencial/
│           ├── adicionar_credencial_usecase.dart
│           ├── atualizar_credencial_usecase.dart
│           ├── buscar_credenciais_usecase.dart
│           ├── buscar_credencial_por_id_usecase.dart
│           ├── excluir_credencial_usecase.dart
│           ├── exportar_credenciais_usecase.dart
│           ├── importar_credenciais_usecase.dart
│           └── pesquisar_credencial_usecase.dart
│
├── injection/                     # Injeção de Dependências
│   └── dependency_injection.dart  # Configuração do GetIt
│
├── presentation/                  # Camada de Apresentação
│   ├── controllers/               # Controladores de estado
│   │   ├── credencial_controller.dart
│   │   └── login_controller.dart
│   ├── screens/                   # Telas da aplicação
│   │   ├── tela_login.dart
│   │   ├── tela_principal.dart
│   │   ├── tela_detalhes_credencial.dart
│   │   └── tela_formulario_credencial.dart
│   └── widgets/                   # Widgets reutilizáveis
│
├── services/                      # Camada de Serviços
│   ├── autenticacao/              # Serviço de autenticação
│   │   ├── i_autenticacao_service.dart
│   │   └── autenticacao_service_impl.dart
│   ├── criptografia/              # Serviço de criptografia
│   │   ├── i_criptografia_service.dart
│   │   └── criptografia_service_impl.dart
│   └── database/                  # Serviço de banco de dados
│       ├── i_database_service.dart
│       └── database_service_impl.dart
│
└── main.dart                      # Ponto de entrada da aplicação
```

## 📚 Documentação das Classes

### Domain Layer

#### Entities (Entidades)

##### `Credencial`
Representa uma credencial armazenada no cofre.

**Atributos:**
- `id`: Identificador único
- `nome`: Nome/título da credencial
- `login`: Usuário/login
- `email`: E-mail associado
- `senha`: Senha (criptografada no armazenamento)
- `notas`: Notas adicionais
- `dataCriacao`: Data de criação
- `dataModificacao`: Data da última modificação

**Métodos principais:**
- `Credencial.nova()`: Cria uma nova credencial com ID e datas automáticas
- `Credencial.vazia()`: Cria uma credencial vazia
- `copyWith()`: Cria uma cópia com campos atualizados
- `validar()`: Valida os campos da credencial
- `toJson()`: Converte para JSON
- `fromJson()`: Cria a partir de JSON

##### `SenhaMestra`
Representa a senha mestra que protege o cofre.

**Atributos:**
- `hashSenha`: Hash criptográfico da senha (nunca armazena senha em texto plano)
- `dataCriacao`: Data de criação
- `dataUltimaModificacao`: Data da última modificação
- `tentativasFalhas`: Contador de tentativas de login com falha
- `dataUltimoAcesso`: Data do último acesso bem-sucedido

**Métodos principais:**
- `SenhaMestra.nova()`: Cria uma nova senha mestra
- `registrarAcessoSucesso()`: Registra login bem-sucedido
- `registrarTentativaFalha()`: Incrementa contador de falhas
- `resetarTentativasFalhas()`: Reseta contador
- `alterarSenha()`: Altera o hash da senha

#### Repositories (Interfaces)

##### `ICredencialRepository`
Interface para operações de credenciais.

**Métodos:**
- `listarTodas()`: Lista todas as credenciais
- `buscarPorId(String id)`: Busca credencial por ID
- `pesquisar(String termo)`: Pesquisa credenciais por termo
- `adicionar(Credencial credencial)`: Adiciona nova credencial
- `atualizar(Credencial credencial)`: Atualiza credencial existente
- `excluir(String id)`: Exclui credencial
- `exportar()`: Exporta credenciais para JSON
- `importar(String json)`: Importa credenciais de JSON

**Retorno:** Todos os métodos retornam `Future<Either<Failure, T>>` para tratamento funcional de erros.

##### `ISenhaMestraRepository`
Interface para operações da senha mestra.

**Métodos:**
- `buscar()`: Busca a senha mestra
- `criar(SenhaMestra senhaMestra)`: Cria nova senha mestra
- `atualizar(SenhaMestra senhaMestra)`: Atualiza senha mestra
- `existe()`: Verifica se já existe senha mestra
- `excluir()`: Exclui senha mestra

#### UseCases (Casos de Uso)

Os UseCases encapsulam a lógica de negócio da aplicação. Cada UseCase tem um único propósito.

##### UseCases de Autenticação

- **`AutenticarUsuarioUseCase`**: Autentica o usuário verificando a senha mestra
- **`CriarSenhaMestraUseCase`**: Cria a primeira senha mestra
- **`AlterarSenhaMestraUseCase`**: Altera a senha mestra atual
- **`RedefinirSenhaMestraUseCase`**: Redefine a senha mestra (requer exclusão de dados)
- **`VerificarPrimeiraConfiguracaoUseCase`**: Verifica se é o primeiro uso do app

##### UseCases de Credencial

- **`AdicionarCredencialUseCase`**: Adiciona nova credencial ao cofre
- **`AtualizarCredencialUseCase`**: Atualiza credencial existente
- **`BuscarCredenciaisUseCase`**: Lista todas as credenciais
- **`BuscarCredencialPorIdUseCase`**: Busca credencial específica
- **`ExcluirCredencialUseCase`**: Exclui credencial do cofre
- **`PesquisarCredencialUseCase`**: Pesquisa credenciais por termo
- **`ExportarCredenciaisUseCase`**: Exporta credenciais para backup
- **`ImportarCredenciaisUseCase`**: Importa credenciais de backup

**Padrão de implementação:**
```dart
class ExemploUseCase {
  final IRepository repository;
  
  ExemploUseCase(this.repository);
  
  Future<Either<Failure, Result>> call(Params params) async {
    // Lógica do caso de uso
    return await repository.metodo(params);
  }
}
```

### Data Layer

#### Models

##### `CredencialModel`
Extensão de `Credencial` com métodos de serialização.

**Métodos adicionais:**
- `toJson()`: Converte para Map<String, dynamic>
- `fromJson(Map<String, dynamic>)`: Cria a partir de JSON
- `toEntity()`: Converte para entidade do domínio

##### `SenhaMestraModel`
Extensão de `SenhaMestra` com métodos de serialização.

#### Repository Implementations

##### `CredencialRepositoryImpl`
Implementação concreta de `ICredencialRepository`.

**Dependências:**
- `IDatabaseService`: Para operações no banco de dados
- `ICriptografiaService`: Para criptografar/descriptografar senhas

**Responsabilidades:**
- Converte entidades em models
- Criptografa senhas antes de salvar
- Descriptografa senhas ao recuperar
- Trata erros e retorna `Either<Failure, T>`

##### `SenhaMestraRepositoryImpl`
Implementação concreta de `ISenhaMestraRepository`.

**Dependências:**
- `IDatabaseService`: Para operações no banco de dados

### Services Layer

#### `ICriptografiaService`
Serviço de criptografia e hash.

**Métodos:**
- `criptografar(String texto)`: Criptografa texto usando AES-256
- `descriptografar(String textoCriptografado)`: Descriptografa texto
- `gerarHash(String texto)`: Gera hash SHA-256
- `verificarHash(String texto, String hash)`: Verifica se hash corresponde ao texto

**Implementação:** `CriptografiaServiceImpl` usa os pacotes `encrypt` e `crypto`.

#### `IDatabaseService`
Serviço de banco de dados.

**Métodos:**
- `inicializar()`: Inicializa o banco Hive
- `fecharConexoes()`: Fecha conexões abertas
- `consultar(String query)`: Executa consulta
- `inserir(String tabela, Map<String, dynamic> dados)`: Insere registro
- `atualizar(String tabela, Map<String, dynamic> dados, String where)`: Atualiza registro
- `excluir(String tabela, String where)`: Exclui registro

**Implementação:** `DatabaseServiceImpl` usa Hive para armazenamento local.

#### `IAutenticacaoService`
Serviço de autenticação e sessão.

**Métodos:**
- `autenticar(String senha)`: Autentica usuário
- `bloquear()`: Bloqueia a sessão
- `estaAutenticado()`: Verifica se está autenticado
- `iniciarTimerBloqueio(int minutos)`: Inicia timer de bloqueio automático
- `resetarTimer()`: Reseta timer de bloqueio

**Implementação:** `AutenticacaoServiceImpl` gerencia estado de autenticação.

### Presentation Layer

#### Controllers

##### `LoginController`
Gerencia o estado e lógica da tela de login.

**Responsabilidades:**
- Validar entrada de senha
- Autenticar usuário
- Criar senha mestra no primeiro uso
- Gerenciar estado de loading
- Tratar erros de autenticação

##### `CredencialController`
Gerencia o estado e lógica das telas de credenciais.

**Responsabilidades:**
- Listar credenciais
- Adicionar nova credencial
- Editar credencial existente
- Excluir credencial
- Pesquisar credenciais
- Exportar/importar credenciais
- Gerenciar estado de loading e erros

#### Screens

##### `TelaLogin`
Tela de autenticação do usuário.

**Funcionalidades:**
- Input de senha mestra
- Criação de senha mestra (primeiro uso)
- Validação de senha
- Mensagens de erro

##### `TelaPrincipal`
Tela principal com lista de credenciais.

**Funcionalidades:**
- Lista de credenciais
- Barra de pesquisa
- Botão para adicionar nova credencial
- Navegação para detalhes
- Menu com opções (exportar, configurações)

##### `TelaDetalhesCredencial`
Tela de visualização de detalhes da credencial.

**Funcionalidades:**
- Exibição de todos os campos
- Copiar senha para área de transferência
- Botões de editar e excluir
- Confirmação de exclusão

##### `TelaFormularioCredencial`
Tela de criação/edição de credencial.

**Funcionalidades:**
- Formulário com validação
- Campos: nome, login, e-mail, senha, notas
- Gerador de senha forte
- Botões de salvar e cancelar

### Core Layer

#### Errors

##### `Failure`
Classe base para representar falhas na aplicação.

**Subclasses:**
- `DatabaseFailure`: Erros de banco de dados
- `CriptografiaFailure`: Erros de criptografia
- `AutenticacaoFailure`: Erros de autenticação
- `ValidationFailure`: Erros de validação
- `NotFoundFailure`: Recurso não encontrado
- `UnknownFailure`: Erros desconhecidos

Cada `Failure` contém uma mensagem descritiva do erro.

### Injection

#### `dependency_injection.dart`
Configuração da injeção de dependências usando GetIt.

**Registro de dependências:**
```dart
// Services (Singleton)
getIt.registerLazySingleton<IDatabaseService>(() => DatabaseServiceImpl());
getIt.registerLazySingleton<IAutenticacaoService>(() => AutenticacaoServiceImpl(...));

// Repositories (Singleton)
getIt.registerLazySingleton<ICredencialRepository>(() => CredencialRepositoryImpl(...));
getIt.registerLazySingleton<ISenhaMestraRepository>(() => SenhaMestraRepositoryImpl(...));

// UseCases (Singleton)
getIt.registerLazySingleton(() => AdicionarCredencialUseCase(...));
getIt.registerLazySingleton(() => AutenticarUsuarioUseCase(...));

// Controllers (Factory - nova instância a cada chamada)
getIt.registerFactory(() => LoginController(...));
getIt.registerFactory(() => CredencialController(...));
```

## 🚀 Como Executar

### Pré-requisitos

- Flutter SDK 3.4.0 ou superior
- Dart SDK 3.4.0 ou superior
- Android Studio / VS Code (com extensões Flutter)
- Git

### Instalação

1. **Clone o repositório:**
```bash
git clone https://github.com/seu-usuario/cofre_de_senhas.git
cd cofre_de_senhas
```

2. **Instale as dependências:**
```bash
flutter pub get
```

3. **Execute o aplicativo:**

Para desktop (Linux/Windows/macOS):
```bash
flutter run -d linux    # Linux
flutter run -d windows  # Windows
flutter run -d macos    # macOS
```

Para mobile:
```bash
flutter run -d android  # Android
flutter run -d ios      # iOS
```

Para web:
```bash
flutter run -d chrome   # Web
```

### Build para produção

**Android:**
```bash
flutter build apk --release
# ou
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

**Desktop:**
```bash
flutter build linux --release   # Linux
flutter build windows --release # Windows
flutter build macos --release   # macOS
```

**Web:**
```bash
flutter build web --release
```

## 🧪 Testes

O projeto possui testes unitários, de widget e de integração.

### Executar todos os testes:
```bash
flutter test
```

### Executar testes com cobertura:
```bash
flutter test --coverage
```

### Visualizar cobertura (Linux/macOS):
```bash
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### Estrutura de testes:
```
test/
├── unit/              # Testes unitários (UseCases, Repositories)
├── widget/            # Testes de widgets
└── integration/       # Testes de integração
```

## 🔒 Segurança

### Medidas de Segurança Implementadas

1. **Criptografia AES-256**: Todas as senhas são criptografadas antes do armazenamento
2. **Hash SHA-256**: Senha mestra nunca é armazenada em texto plano
3. **Armazenamento Local**: Dados não saem do dispositivo do usuário
4. **Bloqueio Automático**: Aplicativo bloqueia após inatividade
5. **Proteção contra Brute Force**: Limite de tentativas de login

### Boas Práticas

- Nunca compartilhe sua senha mestra
- Use senhas fortes e únicas
- Faça backup regular de suas credenciais
- Mantenha o aplicativo atualizado

## 📝 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

## 👨‍💻 Desenvolvedor

Desenvolvido usando Flutter e Clean Architecture.

