# qualidade-e-arquitetura-testes Specification

## Purpose

Define e fiscaliza de forma executável as invariantes de qualidade, integridade comportamental e anti-mocking da suíte de testes do Fixalog conforme o `AGENTS.md`, garantindo fidelidade de produção, ausência de testes pulados e espelhamento completo entre módulos, Fakes e ferramentas.

## Requirements

### Requirement: Proibição de Bibliotecas e Classes de Mock Dinâmico
A suíte de testes e o manifesto de dependências do aplicativo MUST impedir o uso de bibliotecas de mock (`mocktail`, `mockito`) e de classes `extends Mock` ou `with Mock` em todo o diretório de testes unitários e de integração.

#### Scenario: Manifesto de dependências livre de bibliotecas de mock
- **WHEN** a guarda arquitetural inspeciona o manifesto de dependências e o lockfile do aplicativo
- **THEN** nenhum pacote de mocking (`mocktail` ou `mockito`) consta declarado nas dependências ou resolvido no lockfile

#### Scenario: Testes unitários e de integração livres de Mock dinâmico
- **WHEN** a guarda arquitetural analisa os arquivos de teste em `app/test/` e `app/integration_test/`
- **THEN** nenhum arquivo importa `mocktail` ou `mockito` e nenhuma classe estende ou mistura `Mock`

### Requirement: Proibição de Testes Pulados (`skip:`)
A suíte de testes automatizados MUST executar todos os casos declarados sem testes pulados via parâmetro `skip:`, evitando falsa sensação de cobertura em módulos já implementados.

#### Scenario: Rejeição de qualquer teste marcado com skip
- **WHEN** a guarda arquitetural verifica os arquivos `*_test.dart` em `app/test/` e `app/integration_test/`
- **THEN** nenhum teste contém parâmetro `skip:` ativo, e o serviço de recuperação de geração possui testes comportamentais reais executando e passando

### Requirement: Espelhamento 1:1 para Fakes Oficiais e Ferramentas de Release
Toda biblioteca de Fake (`*_fake.dart`) em `app/test/` e todo script Dart em `app/tool/` MUST possuir seu respectivo arquivo de teste espelhado (`*_fake_test.dart` e `app/test/tool/..._test.dart`) verificado automaticamente pela suíte arquitetural.

#### Scenario: Validação automática de espelho para todos os Fakes e ferramentas
- **WHEN** a guarda arquitetural percorre `app/test/**/*_fake.dart` e `app/tool/**/*.dart`
- **THEN** cada arquivo encontrado possui um arquivo espelho de teste correspondente e a verificação falha imediatamente se qualquer espelho estiver ausente

### Requirement: Observabilidade de Falhas de Limpeza na Recuperação de Geração
Ao falhar na remoção de arquivos temporários durante a coleta de lixo de geração interrompida, o serviço de recuperação de geração MUST registrar o erro com rastreamento de pilha no relator oficial de observabilidade sem engolir exceções silenciosamente.

#### Scenario: Falha de remoção de diretório temporário registrada no logger oficial
- **WHEN** a limpeza de arquivos temporários encontra um erro de sistema de arquivos durante a recuperação de uma geração interrompida
- **THEN** o serviço reporta o erro com `StackTrace` ao relator oficial de erros e conclui a redefinição segura da flag de processamento

### Requirement: Proibição de Proxies Dinâmicos (`noSuchMethod` e `extends Fake`) em Testes
Todos os arquivos em `app/test/` e `app/integration_test/` MUST implementar explicitamente os contratos tipados de suas fronteiras externas, proibindo o uso de `noSuchMethod` e de herança `extends Fake` que desligam a verificação estática do compilador.

#### Scenario: Bloqueio estático de noSuchMethod e extends Fake na suíte
- **WHEN** a guarda arquitetural inspeciona todos os arquivos `.dart` em `app/test/` e `app/integration_test/`
- **THEN** nenhum arquivo declara `noSuchMethod` ou `extends Fake`, garantindo que qualquer mudança de assinatura nas fronteiras falhe em tempo de compilação

### Requirement: Centralização Exclusiva de Fakes de Fronteira em `app/test/fakes/`
Toda biblioteca Fake (`*_fake.dart`) MUST residir exclusivamente no diretório canônico `app/test/fakes/`, cobrindo apenas fronteiras externas de hardware, sistema operacional ou rede, sem declarações ad-hoc inline dentro de arquivos `*_test.dart` e sem isolar serviços internos reais.

#### Scenario: Rejeição de Fakes fora do diretório canônico ou duplicados inline
- **WHEN** a guarda arquitetural percorre `app/test/` e `app/integration_test/`
- **THEN** todo arquivo `*_fake.dart` está localizado em `app/test/fakes/` com seu espelho `*_fake_test.dart`, e nenhum arquivo `*_test.dart` declara classes ad-hoc nomeadas como `Fake`

### Requirement: Fidelidade de Fronteira HTTP via Servidor Loopback Real
Testes que exercitam despacho HTTP de serviços de sincronização ou feedback MUST utilizar servidor `HttpServer` real em endereço de loopback local (`127.0.0.1:0`) com encerramento determinístico em teardown, proibindo `package:http/testing.dart` e `MockClient`.

#### Scenario: Proibição de http/testing.dart e MockClient na suíte
- **WHEN** a guarda arquitetural analisa os arquivos de teste em `app/test/` e `app/integration_test/`
- **THEN** nenhum arquivo importa `package:http/testing.dart` nem instancia `MockClient`

### Requirement: Eliminação de Hooks Estáticos Mutáveis de Teste em Produção
Módulos de produção em `app/lib/` MUST receber dependências de fronteira via injeção explícita por construtor, parâmetro ou provider Riverpod, proibindo variáveis estáticas globais mutáveis (`static ... executor* = ...`) criadas apenas para forçar cobertura em testes.

#### Scenario: Injeção limpa sem estado global mutável em visualização e compressão
- **WHEN** testes exercitam compartilhamento, abertura externa ou rasterização de PDF
- **THEN** o comportamento é validado pela interface pública com injeção explícita de dependências sem mutar campos estáticos globais em classes de produção

### Requirement: Testes Comportamentais Focados sobre Persistência SQLite Real e Descrições em PT-BR
Cada bloco `test` ou `testWidgets` MUST validar um único comportamento observável descrito em português brasileiro (PT-BR), e testes de telas dependentes de histórico ou identidade MUST consumir `BancoDadosLocal.abrirEmMemoria()` real com dados persistidos em vez de substituir providers internos de dados por lambdas artificiais.

#### Scenario: Telas de histórico, identidade e navegação exercitadas sobre SQLite em memória
- **WHEN** testes de widget montam as telas principais, configurações, termos ou roteamento inicial com dados de identidade e histórico
- **THEN** os dados são lidos através dos providers reais sobre `BancoDadosLocal.abrirEmMemoria()` sem mocks de `historyProvider`, `currentIdentityProvider` ou `hasIdentityProvider` para cenários nominais

### Requirement: Gate Automatizado de Cobertura LCOV no Pipeline de Pull Requests
O pipeline de validação de Pull Requests MUST executar a suíte Flutter com `--coverage` e validar o relatório LCOV excluindo código gerado, falhando automaticamente quando a cobertura global ficar abaixo do limiar configurado.

#### Scenario: Bloqueio de regressão de cobertura no validador de PR
- **WHEN** o pipeline de validação de PRs executa `flutter test --coverage` e aciona o verificador LCOV
- **THEN** arquivos gerados (`.g.dart`, `.pb*.dart`, `core/l10n/generated/`, `src/rust/`) são excluídos do cálculo e a execução falha com código de saída diferente de zero se a cobertura global cair abaixo do mínimo estabelecido

#### Scenario: Relatório claro de arquivos abaixo de 100% na CLI de cobertura
- **WHEN** o verificador LCOV processa um arquivo `lcov.info` contendo linhas descobertas
- **THEN** o verificador exibe o percentual global, lista os arquivos abaixo de 100% ordenados por linhas descobertas e retorna zero apenas quando o percentual atingir ou superar o limiar mínimo

### Requirement: Cobertura Unitária Automatizada para o Verificador Forense Python
O utilitário forense `verify_signature.py` MUST possuir suíte automatizada de testes unitários em Python executada no pipeline de validação de PRs, cobrindo assinaturas ECDSA válidas, adulteração, chaves inválidas e entradas malformadas.

#### Scenario: Validação positiva e negativa do verificador de assinaturas ECDSA no CI
- **WHEN** o pipeline de validação de PRs executa a suíte `unittest` sobre `verify_signature.py`
- **THEN** cenários de PDF assinado legitimamente retornam verdadeiro (saída `0`) e cenários de payload adulterado, assinatura inválida, chave RSA não-ECDSA, XMP ausente, atributos `fixalog:*` ausentes, Base64 corrompido ou arquivo inexistente retornam falso (saída não zero)
