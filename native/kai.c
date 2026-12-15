#include "libyottadb.h"
#include <openssl/evp.h>
#include <openssl/crypto.h>
#include <stddef.h>

/* Counted inputs; no shell, no passwords in process arguments. */
ydb_status_t kai_hash(int argc, ydb_string_t *password, ydb_string_t *salt, char *out) {
    unsigned char key[32];
    static const char hex[] = "0123456789abcdef";
    size_t i;
    if (argc != 3 || !out) return 1;
    out[0] = '\0';
    if (!password || !salt || password->length > 128 ||
        (salt->length != 64 && salt->length != 32)) return 1;
    if (!PKCS5_PBKDF2_HMAC(password->address, (int)password->length,
            (const unsigned char *)salt->address, (int)salt->length,
            600000, EVP_sha256(), sizeof(key), key)) {
        OPENSSL_cleanse(key, sizeof(key));
        return 1;
    }
    for (i = 0; i < sizeof(key); ++i) {
        out[2*i] = hex[key[i] >> 4];
        out[2*i+1] = hex[key[i] & 15];
    }
    out[64] = '\0';
    OPENSSL_cleanse(key, sizeof(key));
    return 0;
}
