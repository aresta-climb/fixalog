## ADDED Requirements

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
