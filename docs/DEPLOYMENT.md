# Deployment — 2.0

Use the README quick start in a dedicated YottaDB M-mode database with the pinned MIOWS revision. Install a compiler and OpenSSL development headers, then source scripts/crypto-env.sh after setting the YottaDB environment. This compiles a small shared library and sets the external call table location. Startup refuses to proceed if password hashing is unavailable. No secret key environment variable is needed.

For upgrades stop the old listener, back up the database, pull main, source the crypto script and recompile all KAI routines. The new namespace ^KAI2 starts empty. Do not clear ^KAI or ^KAI2 automatically. Set up a new account on /signup.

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
