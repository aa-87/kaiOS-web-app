# Deployment — 2.0

Use the README quick start in a dedicated YottaDB M-mode database with the pinned MIOWS revision. The pinned MIOWS MIOSHA256 routine supplies SHA-256 primitives. KAIPBKDF implements PBKDF2 entirely in M. No application-specific compiler, native library or external call table is required. Startup runs a short known-answer self-test and initializes SHA tables before serving. No secret key environment variable is needed.

For upgrades stop the old listener, back up the database, pull main, ensure MIOWS routines are on the routine path, and recompile all KAI routines. Existing ^KAI2 data is preserved; the password algorithm is unchanged. Do not clear ^KAI or ^KAI2 automatically. Remove old crypto script sourcing from service configuration and unset ydb_xc_kai and GTMXC_kai.

Use HTTPS for remote access and restrict the application to trusted testers until independent authorization, abuse and network tests pass. Keep the native listener behind a firewall/reverse proxy. Unset KAI_INSECURE_LOCAL for HTTPS.

Example Nginx location inside an already configured TLS server:

```nginx
location / {
    proxy_pass http://127.0.0.1:9080;
    proxy_http_version 1.1;
    proxy_set_header Host $http_host;
    proxy_set_header Connection "";
    client_max_body_size 100m;
    client_body_timeout 300s;
    proxy_send_timeout 900s;
    proxy_read_timeout 900s;
    proxy_buffering off;
    proxy_cache off;
    access_log off;
}
```

The application enforces exactly 100,000,000 bytes per file. Configure database records for MIOWS body chunks (32 KiB plus overhead) and disk for temporary request buffers, stored files, journals and concurrent transfers. Proxy body limits and timeouts do not replace app limits. Add edge rate limits, concurrency/disk caps and monitoring before public signup. Never log passwords, cookies or ticket URLs (including error logs where possible). Use a trusted certificate chain; do not disable TLS verification on phones.

Back up the dedicated database and test restores. No account recovery or individual session management UI exists yet. The default allowance is 500,000,000 bytes and 100 files per account. No paid subscription is implemented.

Benchmark with `yottadb -run BENCH^KAIPBKDF` in a disposable database, then measure actual signup/login. The short benchmark extrapolates from 1000 iterations and is not a full-cost timing. Do not reduce the 600000 iteration work factor merely to improve speed. One HTTP password hash runs at a time; busy requests return 503. This is a conservative beta safeguard, not a scalable public authentication architecture.
