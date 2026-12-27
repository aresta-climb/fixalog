## ADDED Requirements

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
