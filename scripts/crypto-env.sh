#!/usr/bin/env bash
# Source after ydb_env_set, before starting the listener.
kai_crypto_build() {
    local root
    root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)" || return 1
    test -n "${ydb_dist:-}" || { echo "Source ydb_env_set first" >&2; return 1; }
    mkdir -p "$root/build" || return 1
    cc -O2 -Wall -Wextra -fPIC -shared -I"$ydb_dist" "$root/native/kai.c" -o "$root/build/libkai.so" -lcrypto || return 1
    printf '%s\n' "$root/build/libkai.so" 'hash: ydb_status_t kai_hash(I:ydb_string_t*, I:ydb_string_t*, O:ydb_char_t* [65])' > "$root/build/kai.xc" || return 1
    export ydb_xc_kai="$root/build/kai.xc"
    export GTMXC_kai="$ydb_xc_kai"
}
kai_crypto_build
