# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors
# SPDX-License-Identifier: MPL-2.0

import base64
import hashlib
import re
import sys

try:
    from cryptography.exceptions import InvalidSignature
    from cryptography.hazmat.primitives import hashes, serialization
    from cryptography.hazmat.primitives.asymmetric import ec
except ImportError:
    print("Por favor, instale a biblioteca cryptography: pip install -r requirements.txt")
    sys.exit(1)


def verify_pdf(pdf_path: str) -> bool:
    """Verifica a integridade e a assinatura ECDSA SHA-256 nos metadados XMP do PDF."""
    print(f"Analisando PDF: {pdf_path}\n")

    try:
        with open(pdf_path, 'rb') as f:
            content = f.read()
    except Exception as e:
        print(f"Erro ao ler arquivo: {e}")
        return False

    # Busca rudimentar pelas tags XMP (no Flutter printing/pdf o XMP não fica criptografado)
    start_tag = b'<x:xmpmeta'
    end_tag = b'</x:xmpmeta>'

    start_idx = content.find(start_tag)
    end_idx = content.find(end_tag)

    if start_idx == -1 or end_idx == -1:
        print("ERRO: Metadados XMP não encontrados no PDF.")
        return False

    xmp_data = content[start_idx:end_idx + len(end_tag)].decode('utf-8', errors='ignore')

    print("XMP Encontrado. Extraindo informações criptográficas...\n")

    # A extração via Regex é direta e evita complexidade com namespaces XML do RDF
    protobuf_b64 = re.search(r'fixalog:protobuf="([^"]+)"', xmp_data)
    signature_b64 = re.search(r'fixalog:signature="([^"]+)"', xmp_data)
    pubkey_b64 = re.search(r'fixalog:publicKey="([^"]+)"', xmp_data)

    if not (protobuf_b64 and signature_b64 and pubkey_b64):
        print("ERRO: Atributos 'fixalog' não encontrados no XMP.")
        return False

    try:
        protobuf_bytes = base64.b64decode(protobuf_b64.group(1), validate=True)
        signature_bytes = base64.b64decode(signature_b64.group(1), validate=True)
        pubkey_pem = base64.b64decode(pubkey_b64.group(1), validate=True).decode('utf-8')
    except Exception as e:
        print(f"ERRO: Falha ao decodificar dados em Base64: {e}")
        return False

    print("--- Chave Pública Extraída ---")
    print(pubkey_pem.strip())
    print("------------------------------\n")

    # 1. Verificar Hash do Protobuf
    computed_hash = hashlib.sha256(protobuf_bytes).hexdigest()
    print(f"Hash do Binário Protobuf (SHA-256): {computed_hash}")

    # 2. Validar Assinatura ECDSA (PyCA cryptography com resistência a ataques de canal lateral)
    try:
        chave_publica = serialization.load_pem_public_key(pubkey_pem.encode('utf-8'))
        if not isinstance(chave_publica, ec.EllipticCurvePublicKey):
            print("\n❌ [FALHA] A chave pública extraída não é ECDSA.")
            return False

        # A assinatura do basic_utils vem em formato ASN.1 DER padrão
        chave_publica.verify(signature_bytes, protobuf_bytes, ec.ECDSA(hashes.SHA256()))
        print("\n✅ [SUCESSO] A assinatura criptográfica é VÁLIDA!")
        print("Isso prova matematicamente que o PDF foi gerado pelo proprietário desta chave e os metadados (Protobuf) não foram adulterados.")
        return True
    except InvalidSignature:
        print("\n❌ [FALHA] A assinatura criptográfica é INVÁLIDA!")
        print("O documento pode ter sido adulterado.")
        return False
    except Exception as e:
        print(f"\n⚠️ [ERRO] Falha durante o processamento da validação ECDSA: {e}")
        return False


if __name__ == '__main__':
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8', errors='replace')
    if len(sys.argv) < 2:
        print("Uso: python verify_signature.py <caminho_do_pdf>")
        sys.exit(2)
    sys.exit(0 if verify_pdf(sys.argv[1]) else 1)
