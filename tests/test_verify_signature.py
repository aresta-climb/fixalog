# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors
# SPDX-License-Identifier: MPL-2.0

import base64
import contextlib
import io
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec, rsa

RAIZ_REPOSITORIO = Path(__file__).resolve().parent.parent
if str(RAIZ_REPOSITORIO) not in sys.path:
    sys.path.insert(0, str(RAIZ_REPOSITORIO))

import verify_signature  # noqa: E402


def _gerar_pdf_xmp(
    protobuf_b64: str,
    signature_b64: str,
    pubkey_b64: str,
) -> bytes:
    xmp = (
        '<x:xmpmeta xmlns:x="adobe:ns:meta/">'
        '<rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">'
        '<rdf:Description xmlns:fixalog="https://arestaclimb.com/ns/fixalog/1.0/" '
        f'fixalog:protobuf="{protobuf_b64}" '
        f'fixalog:signature="{signature_b64}" '
        f'fixalog:publicKey="{pubkey_b64}" />'
        "</rdf:RDF>"
        "</x:xmpmeta>"
    )
    return b"%PDF-1.7\n" + xmp.encode("utf-8") + b"\n%%EOF\n"


def _gerar_par_chaves_ecdsa():
    chave_privada = ec.generate_private_key(ec.SECP256R1())
    chave_publica_pem = chave_privada.public_key().public_bytes(
        encoding=serialization.Encoding.PEM,
        format=serialization.PublicFormat.SubjectPublicKeyInfo,
    )
    return chave_privada, chave_publica_pem


class TestVerifySignature(unittest.TestCase):
    def setUp(self):
        self._dir_temp = tempfile.TemporaryDirectory(prefix="teste_verify_sig_")
        self.dir_temp = Path(self._dir_temp.name)

    def tearDown(self):
        self._dir_temp.cleanup()

    def _executar_verify_pdf(self, caminho: Path):
        saida = io.StringIO()
        with contextlib.redirect_stdout(saida):
            resultado = verify_signature.verify_pdf(str(caminho))
        return resultado, saida.getvalue()

    def test_pdf_valido_com_assinatura_ecdsa_retorna_true(self):
        chave_privada, pubkey_pem = _gerar_par_chaves_ecdsa()
        payload = b"\x08\x01\x12\x0cVia Diedro S"
        assinatura = chave_privada.sign(payload, ec.ECDSA(hashes.SHA256()))

        pdf = self.dir_temp / "laudo_valido.pdf"
        pdf.write_bytes(
            _gerar_pdf_xmp(
                base64.b64encode(payload).decode("ascii"),
                base64.b64encode(assinatura).decode("ascii"),
                base64.b64encode(pubkey_pem).decode("ascii"),
            )
        )

        valido, texto = self._executar_verify_pdf(pdf)
        self.assertIs(valido, True)
        self.assertIn("[SUCESSO]", texto)

    def test_payload_protobuf_adulterado_retorna_false(self):
        chave_privada, pubkey_pem = _gerar_par_chaves_ecdsa()
        payload_original = b"protobuf-original-integro"
        assinatura = chave_privada.sign(
            payload_original, ec.ECDSA(hashes.SHA256())
        )
        payload_adulterado = b"protobuf-adulterado-malicioso"

        pdf = self.dir_temp / "laudo_adulterado.pdf"
        pdf.write_bytes(
            _gerar_pdf_xmp(
                base64.b64encode(payload_adulterado).decode("ascii"),
                base64.b64encode(assinatura).decode("ascii"),
                base64.b64encode(pubkey_pem).decode("ascii"),
            )
        )

        valido, texto = self._executar_verify_pdf(pdf)
        self.assertIs(valido, False)
        self.assertIn("[FALHA]", texto)

    def test_assinatura_de_outra_chave_ecdsa_retorna_false(self):
        chave_assinante, _ = _gerar_par_chaves_ecdsa()
        _, pubkey_diferente = _gerar_par_chaves_ecdsa()
        payload = b"dados-periciais-fixalog"
        assinatura = chave_assinante.sign(payload, ec.ECDSA(hashes.SHA256()))

        pdf = self.dir_temp / "chave_diferente.pdf"
        pdf.write_bytes(
            _gerar_pdf_xmp(
                base64.b64encode(payload).decode("ascii"),
                base64.b64encode(assinatura).decode("ascii"),
                base64.b64encode(pubkey_diferente).decode("ascii"),
            )
        )

        valido, texto = self._executar_verify_pdf(pdf)
        self.assertIs(valido, False)
        self.assertIn("[FALHA]", texto)

    def test_chave_publica_rsa_nao_ecdsa_retorna_false(self):
        chave_rsa = rsa.generate_private_key(
            public_exponent=65537, key_size=2048
        )
        pubkey_rsa_pem = chave_rsa.public_key().public_bytes(
            encoding=serialization.Encoding.PEM,
            format=serialization.PublicFormat.SubjectPublicKeyInfo,
        )

        pdf = self.dir_temp / "chave_rsa.pdf"
        pdf.write_bytes(
            _gerar_pdf_xmp(
                base64.b64encode(b"payload").decode("ascii"),
                base64.b64encode(b"assinatura").decode("ascii"),
                base64.b64encode(pubkey_rsa_pem).decode("ascii"),
            )
        )

        valido, texto = self._executar_verify_pdf(pdf)
        self.assertIs(valido, False)
        self.assertIn("não é ECDSA", texto)

    def test_pdf_sem_tags_xmp_retorna_false(self):
        pdf = self.dir_temp / "sem_xmp.pdf"
        pdf.write_bytes(b"%PDF-1.7\nsem metadados\n%%EOF\n")

        valido, texto = self._executar_verify_pdf(pdf)
        self.assertIs(valido, False)
        self.assertIn("Metadados XMP não encontrados", texto)

    def test_xmp_sem_atributos_fixalog_retorna_false(self):
        pdf = self.dir_temp / "sem_atributos.pdf"
        pdf.write_bytes(
            b"%PDF-1.7\n<x:xmpmeta><rdf:RDF></rdf:RDF></x:xmpmeta>\n%%EOF\n"
        )

        valido, texto = self._executar_verify_pdf(pdf)
        self.assertIs(valido, False)
        self.assertIn("Atributos 'fixalog' não encontrados", texto)

    def test_atributos_base64_invalidos_retorna_false(self):
        pdf = self.dir_temp / "base64_invalido.pdf"
        pdf.write_bytes(_gerar_pdf_xmp("!!!nao-base64!!!", "AA==", "AA=="))

        valido, texto = self._executar_verify_pdf(pdf)
        self.assertIs(valido, False)
        self.assertIn("Falha ao decodificar dados em Base64", texto)

    def test_chave_publica_pem_invalida_retorna_false(self):
        pdf = self.dir_temp / "pem_invalido.pdf"
        pdf.write_bytes(
            _gerar_pdf_xmp(
                base64.b64encode(b"payload").decode("ascii"),
                base64.b64encode(b"assinatura").decode("ascii"),
                base64.b64encode(b"nao-e-um-pem-valido").decode("ascii"),
            )
        )

        valido, texto = self._executar_verify_pdf(pdf)
        self.assertIs(valido, False)
        self.assertIn("Falha durante o processamento da validação ECDSA", texto)

    def test_arquivo_inexistente_retorna_false(self):
        valido, texto = self._executar_verify_pdf(
            self.dir_temp / "nao_existe.pdf"
        )
        self.assertIs(valido, False)
        self.assertIn("Erro ao ler arquivo", texto)

    def test_cli_retorna_codigo_0_para_pdf_valido_1_para_invalido_e_2_sem_argumentos(
        self,
    ):
        script = str(RAIZ_REPOSITORIO / "verify_signature.py")
        chave_privada, pubkey_pem = _gerar_par_chaves_ecdsa()
        payload = b"cli-e2e-fixalog"
        assinatura = chave_privada.sign(payload, ec.ECDSA(hashes.SHA256()))

        pdf_valido = self.dir_temp / "cli_valido.pdf"
        pdf_valido.write_bytes(
            _gerar_pdf_xmp(
                base64.b64encode(payload).decode("ascii"),
                base64.b64encode(assinatura).decode("ascii"),
                base64.b64encode(pubkey_pem).decode("ascii"),
            )
        )
        pdf_invalido = self.dir_temp / "cli_invalido.pdf"
        pdf_invalido.write_bytes(b"%PDF-1.7\ninvalido\n")

        res_valido = subprocess.run(
            [sys.executable, script, str(pdf_valido)],
            capture_output=True,
            text=True,
            encoding="utf-8",
            check=False,
        )
        self.assertEqual(res_valido.returncode, 0)

        res_invalido = subprocess.run(
            [sys.executable, script, str(pdf_invalido)],
            capture_output=True,
            text=True,
            encoding="utf-8",
            check=False,
        )
        self.assertEqual(res_invalido.returncode, 1)

        res_sem_args = subprocess.run(
            [sys.executable, script],
            capture_output=True,
            text=True,
            encoding="utf-8",
            check=False,
        )
        self.assertEqual(res_sem_args.returncode, 2)


if __name__ == "__main__":
    unittest.main()
