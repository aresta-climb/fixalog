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
