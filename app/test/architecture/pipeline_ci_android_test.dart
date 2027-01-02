// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/release_tools/validador_lojas_e_release_notes.dart';

void main() {
  group('Conformidade do Pipeline CI/CD Android — Otimização e Ausência de Rust', () {
    late File workflowFile;
    late String workflowContent;

    setUpAll(() {
      // Localiza o arquivo de workflow a partir de app/ ou da raiz do repositório
      var file = File('../.github/workflows/build_android.yml');
      if (!file.existsSync()) {
        file = File('.github/workflows/build_android.yml');
      }
      expect(
        file.existsSync(),
        isTrue,
        reason: 'O arquivo .github/workflows/build_android.yml deve existir no repositório.',
      );
      workflowFile = file;
      workflowContent = workflowFile.readAsStringSync();
    });

    test('deve conter uma etapa explícita para liberar espaço em disco no início do job', () {
      expect(
        workflowContent.contains('Liberar espaço em disco') ||
            workflowContent.contains('Free disk space'),
        isTrue,
        reason:
            'O runner ubuntu-latest possui espaço em disco limitado (~14 GB livres). '
            'É obrigatório ter um passo para remover pacotes pesados não utilizados '
            '(como .NET, Haskell, Android NDKs não utilizados) antes de iniciar a compilação do Flutter.',
      );
    });

    test('a etapa Setup Flutter DEVE ter cache habilitado (cache: true)', () {
      final lines = workflowContent.split('\n');
      var inFlutterAction = false;
      var hasCacheTrue = false;

      for (final line in lines) {
        if (line.contains('subosito/flutter-action')) {
          inFlutterAction = true;
          continue;
        }
        if (inFlutterAction) {
          if (line.trim().startsWith('- name:') ||
              (line.trim().startsWith('- uses:') && !line.contains('flutter-action'))) {
            inFlutterAction = false;
          } else if (line.contains('cache: true')) {
            hasCacheTrue = true;
          }
        }
      }

      expect(
        hasCacheTrue,
        isTrue,
        reason:
            'A etapa subosito/flutter-action deve manter "cache: true" para acelerar o setup do Flutter entre execuções.',
      );
    });

    test('não deve conter toolchain, cache ou passos de compilação do Rust', () {
      expect(
        workflowContent.contains('rust-toolchain'),
        isFalse,
        reason: 'O pipeline não deve configurar o Rust toolchain após a migração para Dart puro.',
      );
      expect(
        workflowContent.contains('rust-cache'),
        isFalse,
        reason: 'O pipeline não deve usar rust-cache.',
      );
      expect(
        workflowContent.contains('rust_lib_app'),
        isFalse,
        reason: 'O pipeline não deve referenciar artefatos da antiga biblioteca rust_lib_app.',
      );
      expect(
        workflowContent.contains('rust/target'),
        isFalse,
        reason: 'O pipeline não deve referenciar a pasta rust/target.',
      );
    });

    test('deve compilar com ofuscação, separação de símbolos (--split-debug-info=build/symbols) e upload via sentry_dart_plugin', () {
      expect(
        workflowContent.contains('--obfuscate'),
        isTrue,
        reason: 'A compilação de release deve incluir a flag --obfuscate.',
      );
      expect(
        workflowContent.contains('--split-debug-info=build/symbols'),
        isTrue,
        reason:
            'A compilação de release deve separar os símbolos de debug em build/symbols.',
      );
      expect(
        workflowContent.contains('sentry_dart_plugin'),
        isTrue,
        reason:
            'O workflow deve executar sentry_dart_plugin para upload de símbolos ao Sentry.',
      );
    });

    test(
      'release_new_app_version.yml deve possuir input executar_robo_caotico e steps de testes e campanha de 5 minutos com Sentry',
      () {
        var releaseFile = File('../.github/workflows/release_new_app_version.yml');
        if (!releaseFile.existsSync()) {
          releaseFile = File('.github/workflows/release_new_app_version.yml');
        }
        expect(releaseFile.existsSync(), isTrue);
        final releaseContent = releaseFile.readAsStringSync();

        expect(releaseContent, contains('executar_robo_caotico:'));
        expect(releaseContent, contains('flutter analyze --fatal-infos --fatal-warnings'));
        expect(releaseContent, contains('Executar Suíte de Testes (TDD & Regressão)'));
        expect(
          releaseContent,
          contains(
            'flutter test test/caos/robo_caotico_exploratorio_test.dart --dart-define=DURACAO_CAMPANHA_CAOS_SEGUNDOS=300 --dart-define=REPORTAR_SENTRY_CAOS=true',
          ),
        );
        expect(
          releaseContent,
          contains('app/test/caos/caminhos_regressao/*.json'),
        );
        expect(releaseContent, contains('bump_type:'));
        expect(releaseContent, contains('enviar_para_producao:'));
        expect(releaseContent, contains('publicar_nas_lojas:'));
        expect(releaseContent, contains('release_notes:'));
        expect(releaseContent, contains('calcular_versao_release.dart'));
        expect(releaseContent, contains('calcular_proximo_dev.dart'));
        expect(releaseContent, contains('build_e_smoke_android:'));
        expect(releaseContent, contains('build_e_smoke_ios:'));
        expect(releaseContent, contains('cortar_versao:'));
        expect(releaseContent, contains('git push --atomic'));
        final blocoCortar = releaseContent
            .split('cortar_versao:')
            .last
            .split('publicar_android:')
            .first;
        expect(
          blocoCortar.indexOf('flutter pub get'),
          greaterThanOrEqualTo(0),
          reason:
              'cortar_versao DEVE executar flutter pub get antes de dart run calcular_proximo_dev.dart.',
        );
        expect(
          blocoCortar.indexOf('flutter pub get'),
          lessThan(blocoCortar.indexOf('calcular_proximo_dev.dart')),
        );
        expect(releaseContent, contains('publicar_android:'));
        expect(releaseContent, contains('publicar_ios:'));
        expect(releaseContent, contains('submit_ios_review.yml'));
      },
    );

    test(
      'build_android.yml e build_ios.yml devem executar auditoria binária e smoke test pós-build antes da publicação',
      () {
        expect(workflowContent, contains('smoke_test_pacote.dart'));
        expect(workflowContent, contains('ORG_GRADLE_PROJECT_arestaSmokeCi=true'));
        expect(workflowContent, contains('system-images;android-34;google_apis;x86_64'));
        expect(workflowContent, contains('libpulse0'));
        expect(workflowContent, contains('ANDROID_AVD_HOME'));
        expect(workflowContent, contains('kill -0 "\$EMU_PID"'));
        expect(workflowContent.contains('wait-for-device'), isFalse);
        expect(workflowContent, contains('evidencia-smoke-android'));

        var iosFile = File('../.github/workflows/build_ios.yml');
        if (!iosFile.existsSync()) {
          iosFile = File('.github/workflows/build_ios.yml');
        }
        final iosContent = iosFile.readAsStringSync();
        expect(iosContent, contains('flutter build ios --simulator'));
        expect(iosContent, contains('smoke_test_pacote.dart'));
        expect(iosContent, contains('evidencia-smoke-ios'));
      },
    );

    test(
      'build_android.yml, build_ios.yml e submit_ios_review.yml devem manter paridade com aresta_app',
      () {
        expect(
          workflowContent,
          contains("java-version: '21'"),
          reason:
              'build_android.yml deve usar JDK 21 em paridade com aresta_app para compatibilidade com Android Lint do AGP 9.3+.',
        );
        expect(workflowContent.contains("java-version: '17'"), isFalse);
        expect(workflowContent, contains('crashlytics:symbols:upload'));
        expect(workflowContent, contains('1:1025411452942:android:3161d968aec1b093d92c5f'));
        expect(workflowContent, contains('validador_lojas_e_release_notes.dart gerar-whatsnew'));
        expect(workflowContent, contains('release_notes_androidpublisher.json'));
        expect(
          workflowContent,
          contains("tracks: \${{ inputs.enviar_para_producao && 'internal,production' || 'internal' }}"),
        );

        var iosFile = File('../.github/workflows/build_ios.yml');
        if (!iosFile.existsSync()) {
          iosFile = File('.github/workflows/build_ios.yml');
        }
        expect(iosFile.existsSync(), isTrue);
        final iosContent = iosFile.readAsStringSync();
        expect(
          iosContent,
          contains('runs-on: xcode-27'),
          reason:
              'Apple ITMS-90725 exige compilação com iOS 27 SDK ou superior (disponível no runner GA xcode-27 do GitHub Actions).',
        );
        expect(iosContent.contains('runs-on: macos-latest'), isFalse);
        expect(iosContent, contains("xcode-version: '^27.0.0'"));
        expect(iosContent, contains('DTSDKName'));
        expect(iosContent, contains('<key>uploadSymbols</key>'));
        expect(iosContent, contains('upload-symbols'));
        expect(
          iosContent.contains('firebase-ios-sdk/raw/main/Crashlytics/upload-symbols'),
          isFalse,
          reason:
              'build_ios.yml não deve baixar upload-symbols da branch mutável main; deve fixar commit SHA e verificar SHA-256.',
        );
        expect(iosContent, contains('shasum -a 256 -c -'));
        expect(workflowContent, contains('sha256sum -c -'));
        expect(iosContent, contains('6818883254'));

        var submitIosFile = File('../.github/workflows/submit_ios_review.yml');
        if (!submitIosFile.existsSync()) {
          submitIosFile = File('.github/workflows/submit_ios_review.yml');
        }
        expect(submitIosFile.existsSync(), isTrue);
        final submitIosContent = submitIosFile.readAsStringSync();
        expect(submitIosContent, contains('bundle exec fastlane submeter_revisao'));
        expect(workflowContent, contains('salvar_artefatos_staging:'));
        expect(iosContent, contains('salvar_artefatos_staging:'));
      },
    );

    test(
      'workflows recorrentes de caos (15 min contínuo), smoke pós-build condicional e mutation testing incremental estão configurados',
      () {
        String lerWorkflow(String nome) {
          var f = File('../.github/workflows/$nome');
          if (!f.existsSync()) f = File('.github/workflows/$nome');
          expect(f.existsSync(), isTrue, reason: 'Workflow $nome deve existir');
          return f.readAsStringSync();
        }

        final caosYaml = lerWorkflow('robo-caotico-diario.yml');
        expect(caosYaml, contains('DURACAO_CAMPANHA_CAOS_SEGUNDOS=900'));
        expect(caosYaml, contains('MODO_CAMPANHA_CONTINUA_CAOS=true'));
        expect(caosYaml, contains('REPORTAR_SENTRY_CAOS=true'));

        final caosTest = File(
          'test/caos/robo_caotico_exploratorio_test.dart',
        ).readAsStringSync();
        expect(
          caosTest,
          contains('timeout: const Timeout(Duration(minutes: 25))'),
          reason:
              'testWidgets usa defaultTestTimeout=10m que sobrescreve --timeout da CLI; campanha de 15m exige timeout explícito de 25m.',
        );

        final smokeYaml = lerWorkflow('smoke-pos-build-recorrente.yml');
        expect(smokeYaml, contains('LIMITE_7_DIAS=604800'));
        expect(smokeYaml, contains('salvar_artefatos_staging: false'));
        expect(smokeYaml, contains('./.github/workflows/build_android.yml'));
        expect(smokeYaml, contains('./.github/workflows/build_ios.yml'));

        final mutacaoYaml = lerWorkflow('auditoria-mutacao-recorrente.yml');
        expect(mutacaoYaml, contains('LIMITE_7_DIAS=604800'));
        expect(mutacaoYaml, contains('tool/auditor_mutacao.dart'));
        expect(mutacaoYaml, contains('--base-sha'));
      },
    );

    test(
      'fichas de loja em lojas/metadados (9 idiomas), pr-code-validator, release_notes JSON estrito, Fastfile, Gemfile e sincronizar_fichas_lojas.yml cumprem PMA-0055',
      () {
        String lerArquivoRaiz(String caminhoRelativo) {
          var f = File('../$caminhoRelativo');
          if (!f.existsSync()) f = File(caminhoRelativo);
          expect(f.existsSync(), isTrue, reason: '$caminhoRelativo deve existir');
          return f.readAsStringSync();
        }

        // 1. Fichas reais e roteiro de screenshots (zero PNGs em lojas/)
        var dirMetadados = Directory('../lojas/metadados');
        if (!dirMetadados.existsSync()) dirMetadados = Directory('lojas/metadados');
        final validacao = validarFichasLojas(dirMetadados);
        expect(validacao.valido, isTrue, reason: validacao.erros.join('\n'));

        // 2. pr-code-validator.yml valida fichas + submodules: recursive + requirements-lojas.txt
        final prYaml = lerArquivoRaiz('.github/workflows/pr-code-validator.yml');
        expect(prYaml, contains('validador_lojas_e_release_notes.dart validar-fichas'));
        expect(prYaml, contains('requirements-lojas.txt'));
        final blocoPy = prYaml.split('testes-python-verificador:').last;
        expect(blocoPy, contains('submodules: recursive'));

        // 3. release_new_app_version.yml exige JSON estrito
        final releaseYaml = lerArquivoRaiz('.github/workflows/release_new_app_version.yml');
        expect(releaseYaml, contains('json.loads'));
        expect(releaseYaml, contains('validador_lojas_e_release_notes.dart validar-notas'));
        expect(releaseYaml.contains('TAMANHO=\${#NOTAS_LANCAMENTO}'), isFalse);

        // 4. build_android.yml: gerar-whatsnew apenas no job publicar + fallback 9 idiomas
        final blocoBuildSmoke = workflowContent.split('publicar:').first;
        expect(blocoBuildSmoke.contains('gerar-whatsnew'), isFalse);
        final blocoPublicar = workflowContent.split('publicar:').last;
        expect(blocoPublicar, contains('validador_lojas_e_release_notes.dart gerar-whatsnew'));
        expect(blocoPublicar, contains('release_notes_androidpublisher.json'));
        expect(blocoPublicar.contains('[{"language": "pt-BR", "text": notas}]'), isFalse);

        // 5. submit_ios_review.yml: Flutter + env: NOTAS_LANCAMENTO_JSON + notas_json_path
        final submitIosYaml = lerArquivoRaiz('.github/workflows/submit_ios_review.yml');
        expect(submitIosYaml, contains('subosito/flutter-action@'));
        expect(submitIosYaml, contains('NOTAS_LANCAMENTO_JSON:'));
        expect(submitIosYaml, contains('validador_lojas_e_release_notes.dart gerar-notas-ios'));
        expect(submitIosYaml, contains('notas_json_path:'));
        expect(submitIosYaml.contains('notas:"\${{ inputs.release_notes }}"'), isFalse);

        // 6. Gemfile + Fastfile (corte limpo, guard primeira_versao, lane sincronizar_fichas)
        final gemfile = File('ios/Gemfile').readAsStringSync();
        expect(gemfile, contains("gem 'fastlane', '>= 2.230.0'"));

        final fastfile = File('ios/fastlane/Fastfile').readAsStringSync();
        expect(fastfile, contains('notas_json_path'));
        expect(fastfile, contains('JSON.parse'));
        expect(fastfile, contains('primeira_versao'));
        expect(fastfile, contains('lane :sincronizar_fichas'));
        expect(fastfile, contains('get_edit_app_store_version'));
        expect(fastfile, contains('overwrite_screenshots: true'));
        expect(fastfile, contains('submit_for_review: false'));
        expect(fastfile.contains('options[:notas]'), isFalse);

        // 7. sincronizar_fichas_lojas.yml (dry_run: true, SHA-40, SPDX, allowDebugSignForCiSmoke)
        final syncLojasYaml = lerArquivoRaiz('.github/workflows/sincronizar_fichas_lojas.yml');
        expect(syncLojasYaml, contains('SPDX-License-Identifier: MPL-2.0'));
        expect(syncLojasYaml, contains('workflow_dispatch:'));
        expect(syncLojasYaml, contains('default: true'));
        expect(syncLojasYaml, contains('ORG_GRADLE_PROJECT_allowDebugSignForCiSmoke=true'));
        expect(syncLojasYaml, contains('preview-fichas-lojas'));
        expect(
          syncLojasYaml,
          contains('flutter test tool/release_tools/executar_compositor_screenshots_runner.dart'),
        );
        expect(syncLojasYaml, contains('sysui_demo_allowed'));
        expect(syncLojasYaml, contains('-e fully true'));
        expect(syncLojasYaml, contains('scripts/publicar_fichas_google_play.py'));
        expect(syncLojasYaml, contains('bundle exec fastlane sincronizar_fichas'));

        final regexUses = RegExp(r'^\s*-?\s*uses:\s*(\S+)', multiLine: true);
        final usesMatches = regexUses.allMatches(syncLojasYaml).toList();
        expect(usesMatches.isNotEmpty, isTrue);
        final regexSha40 = RegExp(r'@[0-9a-f]{40}$');
        for (final m in usesMatches) {
          expect(
            regexSha40.hasMatch(m.group(1)!),
            isTrue,
            reason: 'Action sem SHA-40 em sincronizar_fichas_lojas.yml: ${m.group(1)}',
          );
        }

        // 8. Publicador Python + requirements-lojas.txt com SPDX
        expect(
          lerArquivoRaiz('scripts/publicar_fichas_google_play.py'),
          contains('SPDX-License-Identifier: MPL-2.0'),
        );
        expect(
          lerArquivoRaiz('scripts/requirements-lojas.txt'),
          contains('google-api-python-client'),
        );
      },
    );
  });
}
