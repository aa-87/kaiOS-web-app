# Troubleshooting — 2.0

- Startup says password self-test failed: verify M mode, the pinned MIOWS routine path and the dedicated database. No crypto build is required. Do not bypass hashing.
- Signup/login slow: run BENCH^KAIPBKDF in a disposable database and measure actual login. Pure M PBKDF2 is CPU-intensive; account service busy means another hash is in progress. Verify timeouts before opening registration.
- Cannot sign in: create a new account; legacy owner key and old sessions no longer work. Check username/password rules and throttling.
- Phone code fails: generate a fresh code in the intended account. Codes are single-use, expire in five minutes and preserve leading zeros. Phone pairing no longer depends on cookies; desktop login still does.
- Library empty: verify the correct account, server and database. Old ^KAI files are not migrated into ^KAI2.
- Long filename rejected: limit is 255 UTF-8 bytes, not characters; controls, dollar signs and path separators are rejected. Rename leading dot/space or trailing space.
- Upload fails: read the per-file error; inspect quota, exact 100 MB app limit, proxy limit, timeouts and disk/database records.
- Save page opens but file fails: check ticket/session expiry and native browser support. Select the file again for a new ticket; test a small known-good MP3. Older browsers may use ASCII fallback filenames.
- Stale design: restart from repository root and inspect MIOTPL cache; do not clear user data.

Use HTTPS for remote deployment; do not expose raw port 9080. Include sanitized errors, commit, phone firmware, file size and failing stage in reports, never passwords or tokens.

## Signup or login: request origin not accepted

This check runs before password hashing. Login and signup pages use a same-origin referrer policy so older browsers can send a usable Origin on form submission. Browsers reporting Sec-Fetch-Site: same-origin are accepted even when a reverse proxy rewrites Host or Origin is null. Cross-site and same-site (different origin) browser submissions are rejected. Older browsers with Origin but no Fetch Metadata must match the request Host; preserve the original host and port with `proxy_set_header Host $http_host;`. If Origin is absent, legacy clients remain supported. Open the application directly (not inside an embedded cross-site frame) and reload the form after updating. Download and ticket pages retain no-referrer. Do not disable origin checks or weaken password hashing to solve this error.
