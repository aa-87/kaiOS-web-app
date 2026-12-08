# Pocket Transfer — KaiOS web app

A private single-owner file library for a desktop browser and a KaiOS flip phone, built with MUMPS, YottaDB, MIOWS and MIOTPL SSR. No SPA, npm, CDN or additional server runtime.

## Run in a dedicated Linux/YottaDB development environment

Pin MIOWS to the revision reviewed for this application:

```sh
git clone https://github.com/aa-87/MIOWS.git vendor/MIOWS
git -C vendor/MIOWS checkout 89eddb3a664b3e3e8f6f957beb4a71d4b0511555
source /opt/yottadb/current/ydb_env_set
export ydb_chset=M
export ydb_routines="$PWD/routines $PWD/vendor/MIOWS/routines $ydb_routines"
export KAI_OWNER_KEY="$(openssl rand -hex 32)"
# Keep the generated key securely; persist outside the repo if needed.
printf '%s\n' "$KAI_OWNER_KEY"
# Only for isolated HTTP development:
export KAI_INSECURE_LOCAL=1
yottadb -run serve^KAIAPP
```

Run from this repository root. Use a dedicated database/global directory with records large enough for the framework request buffers (see MIOWS deployment and CI setup), and sufficient disk for temporary bodies, journal and the library. Never use a live MIOWS database. The application requires M character mode for byte-exact transfers. Open http://127.0.0.1:9080/ in a desktop browser. The listener binds by port, not interface: firewall it before starting.

For remote use, unset KAI_INSECURE_LOCAL, configure a dedicated HTTPS origin with a TLS reverse proxy, block direct access to port 9080 and use a certificate chain your phone trusts. Do not weaken TLS for old phones. Ensure the proxy accepts 10 MiB uploads, allows sufficient time for slow connections, and sends Cache-Control: no-store on private pages and redirects; disable access logs containing private names. Never put an owner key or pairing code in a URL. Restrict this initial release to trusted users and network until integration tests and security review are complete.

## Workflow

1. Open the site on your computer and enter your existing owner key. The desktop dashboard automatically displays an eight-digit pairing code when no phone is paired.
2. On the phone, open the same origin (the desktop shows the `/phone` address). KaiOS browsers get a dedicated code-entry screen automatically; `/phone` also works on other browsers. Enter all eight digits and select Connect. No owner key, username or password on the phone.
3. Select and upload one or more files on the computer; successful batches refresh the library automatically. Codes last five minutes, have five guesses and are consumed once; the phone gets a separate seven-day session cookie. The desktop polls for pairing status. Use New code if it expires or to pair another phone. Supported filenames are conservative ASCII. Limit: 10 MiB/file, 100 files or 200 MiB total.
4. Search filenames, select a file and follow the browser download prompt. Use the phone's native music player/file manager to open saved music.
5. The owner can remove files. Sign out to revoke the current session.

The library is a single private workspace, not a multi-tenant product. The phone is read-only. Music lookup searches the uploaded library; external music providers, conversion, metadata/tag indexing and automatic local storage access are intentionally not implemented. Upload only files you own or have permission to transfer.

## Browser-specific UI

- `/`: chooses a layout based on the KaiOS user agent (case-insensitive); authenticated phone sessions always use the compact library.
- `/desktop`: explicit desktop dashboard and owner sign-in.
- `/phone`: explicit lightweight phone view, useful for testing in a private browser window or on devices without a KaiOS UA.
- Phone pages have no JavaScript, external fonts, gradients or dependencies. Desktop pages have separate CSS, upload and pairing-status scripts. Browser navigation and downloads remain native.
- A paired session is valid for seven days; the dashboard counts active phone sessions, not whether a device is currently online. Polling never reveals the code or regenerates it. Refreshing the desktop generates a code if no phone is paired and no valid code exists.
- If your phone is on another device, do not use 127.0.0.1; use the same reachable HTTPS origin, with a trusted certificate. For isolated LAN HTTP testing only, the existing KAI_INSECURE_LOCAL=1 setting is required for non-Secure cookies. Never expose the raw MIOWS port publicly.

No database migration, owner key rotation or re-upload is needed for this update. Stop/restart the application from the same directory and database. If MIOTPL's compiled template cache is stale, clear the app's template cache offline according to MIOWS documentation.

## Architecture

- KAIAPP: MIOWS registration hook, home handler and SSR.
- KAIAUTH: OS randomness, opaque sessions, owner login and bounded pairing.
- KAIFILE: validated names, chunked private global storage, pagination, download and deletion.
- templates/: escaped Mustache pages; no untrusted callable values.
- public/: separate lightweight phone CSS and vibrant desktop CSS, desktop-only upload and pairing helpers; no script required for phone navigation or downloads.
- KAITEST: helper tests.

All private state is under ^KAI; MIOWS retains its own request/configuration globals. Uploads use the native body iterator and 2048-byte storage chunks; only published metadata is listed. Downloads use MIOHTTP chunked streaming with attachment disposition. There is no range/resume yet. Device-specific download behavior, SD-card selection and file picker support are controlled by KaiOS, not the site.

## Verification

Run `yottadb -run KAITEST` in a disposable M-mode environment with both routine paths set. See docs/TESTING.md for the network and device acceptance checklist. The desktop upload path was reported working by the owner before this UI update. The new pairing and layout changes still need YottaDB and real-device testing.

References: [MIOWS API](https://github.com/aa-87/MIOWS/blob/main/docs/API.md), [template context security](https://github.com/aa-87/MIOWS/blob/main/docs/TEMPLATE-CONTEXT.md), [deployment](https://github.com/aa-87/MIOWS/blob/main/docs/DEPLOYMENT.md), [KaiOS D-pad guidance](https://developer.kaiostech.com/docs/getting-started/main-concepts/dpad-navigation/).

## Phone download troubleshooting

The phone opens a small Save to phone page first, then uses a named attachment URL with a known Content-Length. No JavaScript or credentials in URLs. The desktop counts a phone session only after an authenticated library request. If the code is accepted but the cookie is missing, the phone shows a diagnostic message; check cookies and that both devices use the same reachable origin. Keep HTTPS and Secure cookies for public deployment. Device-specific download prompts still require real hardware verification.
