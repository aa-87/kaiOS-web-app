# Installation and deployment

[Back to README](../README.md) · [Architecture](ARCHITECTURE.md)

## Runtime and isolation

Use Linux and YottaDB in M character mode. CI installs r2.02. The reviewed MIOWS revision is `89eddb3a664b3e3e8f6f957beb4a71d4b0511555`.

Prepare a dedicated global directory and database and run under an unprivileged identity. Do not reuse a live database belonging to another app. Configure records large enough for MIOWS request buffers and the 2048-byte storage chunks; budget disk for data, temporary requests, journals and backups. See the [MIOWS deployment guide](https://github.com/aa-87/MIOWS/blob/main/docs/DEPLOYMENT.md).

Start from the repository root so relative template and public paths resolve. Follow [quick start](../README.md#quick-start).

| Setting | Purpose |
| --- | --- |
| KAI_OWNER_KEY | Required 64 lowercase hexadecimal characters; generate once with openssl rand -hex 32 |
| KAI_INSECURE_LOCAL | 1 for isolated HTTP testing only; unset for Secure cookies |
| ydb_chset | M, required for binary HTTP |
| ydb_routines | App and pinned MIOWS routines plus normal YottaDB routine path |
| ydb_gbldir | Dedicated global directory |
| Listener | Port 9080 in serve^KAIAPP |
| Body limit | 10 MiB |
| Read body timeout | 60 seconds, inherited key readBodyMs |

Keep the key outside the repository, URLs and logs. Use restricted service configuration or a secret manager. Changing shell variables after startup does not change the running listener.

## Network access

Isolated LAN HTTP testing is possible with KAI_INSECURE_LOCAL=1 before startup. Credentials and files are not encrypted on HTTP. MIOWS binds by port, not interface; firewall the native listener.

For remote access use a dedicated HTTPS hostname and a certificate chain trusted by the phone. Unset KAI_INSECURE_LOCAL, block external access to native port 9080, and run behind a trusted TLS reverse proxy. Do not weaken TLS for older phones. Allow 10 MiB request bodies and sufficient time for slower connections. Disable logs containing private filenames and do not cache authenticated responses.

Example Nginx location inside an existing HTTPS virtual host (not a complete TLS or firewall configuration):

```nginx
location / {
    proxy_pass http://127.0.0.1:9080;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header Connection "";
    client_max_body_size 10m;
    client_body_timeout 120s;
    proxy_send_timeout 120s;
    proxy_read_timeout 120s;
    proxy_buffering off;
    proxy_cache off;
    access_log off;
}
```

Review local proxy security, logs, certificate configuration and timeouts. Restrict the early release to trusted users until network, security and device acceptance tests pass.

## Updates

Back up the dedicated database using a YottaDB-consistent procedure. Stop the server and confirm no connection jobs are still writing before updating.

```sh
yottadb -run stop^MIO
git pull --ff-only origin main
for routine in routines/*.m; do
    "$ydb_dist/mumps" "$routine" || exit 1
done
yottadb -run serve^KAIAPP
```

Reuse the same environment, database and owner key. Test in a disposable environment first. If templates remain stale, consult MIOTPL cache documentation and clear the relevant cache entries offline; never clear the library globals for a template refresh.

## Backups and lost devices

Preserve global directory, database, relevant journals and restricted key configuration; test restoring into a separate environment. There is no device-revocation UI yet.

To revoke all sessions, stop the listener and connection jobs, back up, then clear only ^KAI("session") and ^KAI("pair") in a trusted administration session. This signs out all devices and invalidates pending codes; it does not delete ^KAI("meta") or ^KAI("data"). Rotate the owner key separately if exposed.

File deletion does not guarantee secure erasure from journals, free space or backups. Follow your retention policy. No formal security audit is claimed.
