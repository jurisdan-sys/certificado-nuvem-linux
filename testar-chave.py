#!/usr/bin/python3 -I
"""Testa se o sistema consegue usar a chave da nuvem, pelo caminho do Web Signer.

So procura a chave e chama C_SignInit. NAO faz login, NAO assina, NAO pede senha nem codigo.
So abre sessao no token RemoteID; nao usa chave nem PIN de outro dispositivo.
Saida 0 = ok; 1 = problema.
"""
import ctypes as c
import sys

U, V = c.c_ulong, c.c_void_p
PROXY = "/usr/lib/x86_64-linux-gnu/p11-kit-proxy.so"


class Atributo(c.Structure):
    _fields_ = [("tipo", U), ("valor", V), ("tam", U)]


class Mecanismo(c.Structure):
    _fields_ = [("tipo", U), ("param", V), ("tam", U)]


def main():
    try:
        lib = c.CDLL(PROXY)
    except OSError as e:
        print("FALHA: nao abriu", PROXY, e)
        return 1
    p = V()
    if lib.C_GetFunctionList(c.byref(p)) or not p.value:
        print("FALHA: p11-kit sem lista de funcoes")
        return 1
    fs = c.cast(p.value + 8, c.POINTER(V))  # ordem das funcoes do PKCS#11 2.40

    def f(i, *t):
        return c.CFUNCTYPE(U, *t)(fs[i])

    if r := f(0, V)(None):
        print("FALHA: C_Initialize", hex(r))
        return 1
    try:
        n = U(64)
        slots = (U * 64)()
        if r := f(4, c.c_ubyte, V, V)(1, slots, c.byref(n)):
            print("FALHA: C_GetSlotList", hex(r))
            return 1
        for s in slots[: n.value]:
            info = c.create_string_buffer(256)
            if f(6, U, V)(s, info) or not info.raw[:32].startswith(b"RemoteID"):
                continue
            h = U()
            if r := f(12, U, U, V, V, V)(s, 4, None, None, c.byref(h)):
                print("FALHA: C_OpenSession", hex(r))
                return 1
            classe = c.create_string_buffer((3).to_bytes(8, "little"), 8)  # chave privada
            at = Atributo(0, c.cast(classe, V), 8)
            obj, q = (U * 4)(), U()
            r1 = f(26, U, V, U)(h, c.byref(at), 1)
            r2 = f(27, U, V, U, V)(h, obj, 4, c.byref(q))
            f(28, U)(h)
            if r1 or r2 or not q.value:
                print("FALHA: RemoteID sem chave (entre na conta no Ancora)", hex(r1), hex(r2))
                return 1
            m = Mecanismo(1, None, 0)  # CKM_RSA_PKCS
            r = f(42, U, V, U)(h, c.byref(m), obj[0])
            f(13, U)(h)
            if r == 0x60:
                print("FALHA: chave recusada (CKR_KEY_HANDLE_INVALID): p11-kit incompativel")
                return 1
            if r:
                print("FALHA: C_SignInit", hex(r))
                return 1
            print("OK: a chave da nuvem foi aceita (nada foi assinado).")
            return 0
        print("FALHA: RemoteID nao apareceu. Abra o Ancora e entre na conta.")
        return 1
    finally:
        f(1, V)(None)


sys.exit(main())
