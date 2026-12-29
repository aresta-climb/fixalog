# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors
# SPDX-License-Identifier: MPL-2.0

from __future__ import annotations

import base64
import json
import sys
import tempfile
import unittest
from pathlib import Path

RAIZ_REPO = Path(__file__).resolve().parents[1]
DIR_SCRIPTS = RAIZ_REPO / "scripts"
if str(DIR_SCRIPTS) not in sys.path:
    sys.path.insert(0, str(DIR_SCRIPTS))

import publicar_fichas_google_play as publicador  # noqa: E402


class _ExecutavelSimulado:
    def __init__(self, acao):
        self._acao = acao

    def execute(self, num_retries: int = 0):  # noqa: ARG002
        return self._acao()


class _ListingsSimulado:
    def __init__(self, registro: list[tuple], falhar_em_locale: str | None):
        self._registro = registro
        self._falhar_em_locale = falhar_em_locale

    def update(self, *, packageName: str, editId: str, language: str, body: dict):
        def _exec():
            self._registro.append(("listings.update", packageName, editId, language, body))
            if self._falhar_em_locale == language:
                raise RuntimeError(f"Erro HTTP simulado em {language}")
            return {"language": language}

        return _ExecutavelSimulado(_exec)


class _ImagesSimulado:
    def __init__(self, registro: list[tuple], falhar_upload_em: str | None):
        self._registro = registro
        self._falhar_upload_em = falhar_upload_em

    def deleteall(self, *, packageName: str, editId: str, language: str, imageType: str):
        def _exec():
            self._registro.append(("images.deleteall", packageName, editId, language, imageType))
            return {}

        return _ExecutavelSimulado(_exec)

    def upload(self, *, packageName: str, editId: str, language: str, imageType: str, media_body):
        def _exec():
            caminho = getattr(media_body, "caminho", str(media_body))
            self._registro.append(
                ("images.upload", packageName, editId, language, imageType, Path(caminho).name)
            )
            if self._falhar_upload_em == language:
                raise RuntimeError(f"Falha upload simulada em {language}")
            return {"image": {"id": Path(caminho).stem}}

        return _ExecutavelSimulado(_exec)


class _EditsSimulado:
    def __init__(self, registro: list[tuple], *, falhar_upload_em: str | None = None):
        self._registro = registro
        self._listings = _ListingsSimulado(registro, None)
        self._images = _ImagesSimulado(registro, falhar_upload_em)

    def insert(self, *, packageName: str, body: dict):
        def _exec():
            self._registro.append(("edits.insert", packageName, body))
            return {"id": "edit-fixalog-001"}

        return _ExecutavelSimulado(_exec)

    def listings(self):
        return self._listings

    def images(self):
        return self._images

    def commit(self, *, packageName: str, editId: str):
        def _exec():
            self._registro.append(("edits.commit", packageName, editId))
            return {"id": editId}

        return _ExecutavelSimulado(_exec)


class _ServicoAndroidPublisherSimulado:
    def __init__(self, *, falhar_upload_em: str | None = None):
        self.registro: list[tuple] = []
        self._edits = _EditsSimulado(self.registro, falhar_upload_em=falhar_upload_em)

    def edits(self):
        return self._edits


class _MidiaSimulada:
    def __init__(self, caminho: str):
        self.caminho = caminho


def _criar_lote_valido(raiz: Path) -> tuple[Path, Path]:
    listings: dict[str, dict[str, str]] = {}
    dir_shots = raiz / "screenshots"
    for item in publicador.obter_catalogo_idiomas():
        loc = item["locale_google_play"]
        listings[loc] = {
            "bcp47": item["codigo_bcp47"],
            "title": f"Fixalog {loc}",
            "shortDescription": f"Curta {loc}",
            "fullDescription": f"Completa {loc}",
        }
        pasta = dir_shots / loc
        pasta.mkdir(parents=True, exist_ok=True)
        for idx in range(1, 6):
            (pasta / f"0{idx}_tela_{idx}.png").write_bytes(b"\x89PNG\r\n\x1a\n")
    arq_listings = raiz / "listings.json"
    arq_listings.write_text(json.dumps(listings, ensure_ascii=False), encoding="utf-8")
    return arq_listings, dir_shots


class TestePublicarFichasGooglePlayFixalog(unittest.TestCase):
    def test_prepara_credencial_em_temp_e_valida_paridade_com_aresta_api(self) -> None:
        catalogo = publicador.obter_catalogo_idiomas()
        self.assertEqual(len(catalogo), 9)
        self.assertEqual(
            [i["locale_google_play"] for i in catalogo],
            ["pt-BR", "en-US", "es-ES", "fr-FR", "de-DE", "it-IT", "nl-NL", "ja-JP", "ar"],
        )

        cred = {
            "client_email": "fixalog-bot@aresta.iam.gserviceaccount.com",
            "private_key": "-----BEGIN PRIVATE KEY-----\\nXYZ\\n-----END PRIVATE KEY-----",
        }
        b64 = base64.b64encode(json.dumps(cred).encode("utf-8")).decode("ascii")
        with tempfile.TemporaryDirectory() as tmp:
            caminho = publicador.preparar_arquivo_credencial_temp(b64, Path(tmp))
            dados = json.loads(caminho.read_text(encoding="utf-8"))
            self.assertEqual(dados["client_email"], cred["client_email"])
            self.assertIn("\nXYZ\n", dados["private_key"])

        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaises(ValueError):
                publicador.preparar_arquivo_credencial_temp("", Path(tmp))

    def test_publica_9_idiomas_e_45_screenshots_em_transacao_atomica(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            arq_listings, dir_shots = _criar_lote_valido(Path(tmp))
            servico = _ServicoAndroidPublisherSimulado()

            resumo = publicador.publicar_fichas_atomicas(
                servico=servico,
                package_name="com.arestaclimb.fixalog",
                listings_json=arq_listings,
                dir_screenshots=dir_shots,
                criador_midia=_MidiaSimulada,
            )

            self.assertEqual(resumo["idiomas_publicados"], 9)
            self.assertEqual(resumo["screenshots_enviados"], 45)
            self.assertEqual(servico.registro[0][0], "edits.insert")
            self.assertEqual(
                servico.registro[-1],
                ("edits.commit", "com.arestaclimb.fixalog", "edit-fixalog-001"),
            )

    def test_aborta_sem_commit_em_falha_http_e_rejeita_lote_incompleto(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            arq_listings, dir_shots = _criar_lote_valido(Path(tmp))
            servico = _ServicoAndroidPublisherSimulado(falhar_upload_em="ja-JP")

            with self.assertRaises(RuntimeError):
                publicador.publicar_fichas_atomicas(
                    servico=servico,
                    package_name="com.arestaclimb.fixalog",
                    listings_json=arq_listings,
                    dir_screenshots=dir_shots,
                    criador_midia=_MidiaSimulada,
                )
            self.assertEqual([r for r in servico.registro if r[0] == "edits.commit"], [])

            dados = json.loads(arq_listings.read_text(encoding="utf-8"))
            dados.pop("ar")
            arq_listings.write_text(json.dumps(dados), encoding="utf-8")
            servico_limpo = _ServicoAndroidPublisherSimulado()
            with self.assertRaises(ValueError):
                publicador.publicar_fichas_atomicas(
                    servico=servico_limpo,
                    package_name="com.arestaclimb.fixalog",
                    listings_json=arq_listings,
                    dir_screenshots=dir_shots,
                    criador_midia=_MidiaSimulada,
                )
            self.assertEqual(servico_limpo.registro, [])

    def test_cli_main_limpa_credencial_temporaria_e_valida_erros_de_entrada(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            arq_listings, dir_shots = _criar_lote_valido(raiz)
            dir_runner_temp = raiz / "runner_temp"
            cred_json = json.dumps(
                {
                    "client_email": "fixalog-bot@aresta.iam.gserviceaccount.com",
                    "private_key": "-----BEGIN PRIVATE KEY-----\nABC\n-----END PRIVATE KEY-----",
                }
            )
            servico = _ServicoAndroidPublisherSimulado()
            cred_vista: list[Path] = []

            def _fabrica_servico(caminho_sa: Path):
                cred_vista.append(caminho_sa)
                self.assertTrue(caminho_sa.exists())
                return servico

            rc = publicador.main(
                [
                    "--package-name",
                    "com.arestaclimb.fixalog",
                    "--listings-json",
                    str(arq_listings),
                    "--dir-screenshots",
                    str(dir_shots),
                ],
                criador_servico=_fabrica_servico,
                criador_midia=_MidiaSimulada,
                ambiente={
                    "ANDROID_PLAY_STORE_CONFIG_JSON": cred_json,
                    "RUNNER_TEMP": str(dir_runner_temp),
                },
            )
            self.assertEqual(rc, 0)
            self.assertEqual(len(cred_vista), 1)
            self.assertFalse(cred_vista[0].exists())

            with self.assertRaises(FileNotFoundError):
                publicador.obter_catalogo_idiomas(raiz / "contrato_inexistente.py")
            with self.assertRaises(ValueError):
                publicador.preparar_arquivo_credencial_temp("!!!base64-invalido!!!", raiz)
            with self.assertRaises(ValueError):
                publicador.preparar_arquivo_credencial_temp(json.dumps({}), raiz)
            with self.assertRaises(ValueError):
                publicador.validar_lote_publicacao(raiz / "nao_existe.json", dir_shots)

            arq_lista = raiz / "lista.json"
            arq_lista.write_text("[]", encoding="utf-8")
            with self.assertRaises(ValueError):
                publicador.validar_lote_publicacao(arq_lista, dir_shots)

            (dir_shots / "ar" / "05_tela_5.png").unlink()
            with self.assertRaises(ValueError):
                publicador.validar_lote_publicacao(arq_listings, dir_shots)

            for arq in (dir_shots / "ar").iterdir():
                arq.unlink()
            (dir_shots / "ar").rmdir()
            with self.assertRaises(ValueError):
                publicador.validar_lote_publicacao(arq_listings, dir_shots)


if __name__ == "__main__":
    unittest.main()
