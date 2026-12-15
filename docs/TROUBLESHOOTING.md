# Troubleshooting — 2.0

- Startup says crypto unavailable: install compiler/OpenSSL development headers, source ydb_env_set then scripts/crypto-env.sh in the same shell; inspect build errors. Do not bypass hashing.
- Cannot sign in: create a new account; legacy owner key and old sessions no longer work. Check username/password rules and throttling.
- Phone code fails: generate a fresh code in the intended account. Codes are single-use, expire in five minutes and preserve leading zeros. Phone pairing no longer depends on cookies; desktop login still does.
- Library empty: verify the correct account, server and database. Old ^KAI files are not migrated into ^KAI2.
- Long filename rejected: limit is 255 UTF-8 bytes, not characters; controls, dollar signs and path separators are rejected. Rename leading dot/space or trailing space.
- Upload fails: read the per-file error; inspect quota, exact 100 MB app limit, proxy limit, timeouts and disk/database records.
- Save page opens but file fails: check ticket/session expiry and native browser support. Select the file again for a new ticket; test a small known-good MP3. Older browsers may use ASCII fallback filenames.
- Stale design: restart from repository root and inspect MIOTPL cache; do not clear user data.

Use HTTPS for remote deployment; do not expose raw port 9080. Include sanitized errors, commit, phone firmware, file size and failing stage in reports, never passwords or tokens.
