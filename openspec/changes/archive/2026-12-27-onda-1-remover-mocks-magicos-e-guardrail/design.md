# Design

## Context

Veja `proposal.md` para a motivação completa. Na Onda 1 do plano de conformidade dos testes do Fixalog com o `AGENTS.md`, atuamos sobre as 4 lacunas mais críticas e de menor acoplamento cruzado: remoção do `mocktail` residual, eliminação do mock mágico de `GenerationNotifier` em `generation_progress_dialog_test.dart`, implementação dos testes reais de `GenerationRecoveryService` (com observabilidade no Sentry no lugar do `catch (_) {}`) e criação do teste arquitetural executável que impede regressões imediatas.

## Goals / Non-Goals

**Goals:**
- Remover `mocktail` de `app/pubspec.yaml` e `app/pubspec.lock`.
- Substituir `_FakeGenerationNotifier` (`noSuchMethod`) por instância real de `GenerationNotifier` em `generation_progress_dialog_test.dart`.
- Substituir os 2 testes pulados com `skip:` em `generation_recovery_service_test.dart` por cobertura comportamental completa de `GenerationRecoveryService`, corrigindo o `catch (_) {}` silencioso em `generation_recovery_service.dart`.
- Estabelecer `app/test/architecture/conformidade_testes_agents_test.dart` bloqueando `mocktail`/`mockito`, `extends Mock`/`with Mock`, `skip:` e ausência de espelho em `*_fake.dart` e `app/tool/`.

**Non-Goals:**
- Remoção de `noSuchMethod` em `plugin_notificacoes_locais_fake.dart` e `FakeFFmpegKitPlatform`, criação de adaptadores de fronteira para plugins externos, unificação de Fakes e substituição de `http.MockClient` por `HttpServer` loopback (escopo da **Onda 2**).
- Fatiamento de mega-testes, substituição de hooks estáticos mutáveis e tradução de títulos em inglês (escopo da **Onda 3**).
- Gate de `--coverage` no CI e testes Python de `verify_signature.py` (escopo da **Onda 4**).

## Decisions

### 1. Estado inicial opcional em `GenerationNotifier` para eliminar `_FakeGenerationNotifier`
- **Decisão:** Adicionar parâmetro nomeado opcional `GenerationState? estadoInicial` ao construtor de `GenerationNotifier` (`super(estadoInicial ?? GenerationState())`), mantendo 100% de compatibilidade com todos os chamadores existentes.
- **Justificativa:** Permite que `generation_progress_dialog_test.dart` instancie um `GenerationNotifier` **real** (com `MediaCompressorServiceFake`, `GenerationRecoveryService` real, `SessionBundleManager` real e `CryptoServiceFake`) diretamente no estado de carregamento, conclusão ou erro que o diálogo deve renderizar, eliminando `implements GenerationNotifier` + `noSuchMethod`.
- **Alternativa descartada:** Executar a esteira inteira de geração EPUB dentro de cada widget test do diálogo tornaria o teste acoplado a todo o pipeline de mídia/assinatura para inspecionar um estado transitório (`progress: 0.5`) ou erro de UI.

### 2. Reporte explícito ao `RegistroLogger` na falha de `garbageCollect()`
- **Decisão:** Injetar opcionalmente `RegistroLogger? logger` (default `RegistroLogger.instancia`) e `void Function(Directory dir)? removedorDiretorio` (default `(d) => d.deleteSync(recursive: true)`) em `GenerationRecoveryService`, registrando exceções de remoção via `logError(..., error: erro, stackTrace: stackTrace)` em vez de `catch (_) {}`.
- **Justificativa:** Cumpre o Princípio VIII (proibição de engolimento silencioso + observabilidade no Sentry) e permite testar a ramificação de erro de I/O de forma 100% determinística em Windows e Linux (onde `chmod` de diretório não impede deleção consistentemente).

### 3. Guarda arquitetural incremental (`conformidade_testes_agents_test.dart`)
- **Decisão:** Implementar na Onda 1 todas as verificações que já são 100% verdadeiras após esta PR (`mocktail`/`mockito`, `extends Mock`/`with Mock`, `skip:`, espelhos `*_fake_test.dart` e `app/test/tool/`), projetando o arquivo para receber novas regras na Onda 2 (`noSuchMethod`, `extends Fake`, `http/testing.dart`).
- **Justificativa:** Garante que nenhuma regressão possa entrar a partir da PR 1 sem bloquear o CI antes da Onda 2.

## Risks / Trade-offs

- **Regex sobre arquivos Dart na guarda arquitetural** → Mitigação: ignorar comentários de linha (`//`) e strings de descrição ao buscar `extends Mock`, `with Mock` e `skip:`, além de excluir o próprio arquivo da guarda quando necessário, evitando falsos positivos sem abrir brechas reais.
- **Dependência transitiva de `mocktail` em `pubspec.lock`** → Mitigação: rodar `flutter pub get` após remover `mocktail` de `pubspec.yaml` e confirmar que nenhum outro pacote puxa `mocktail` transitivamente.
