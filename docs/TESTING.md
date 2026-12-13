# Testing and acceptance

[Back to README](../README.md) · [Troubleshooting](TROUBLESHOOTING.md)

## Automated gate

The [regression workflow](https://github.com/aa-87/kaiOS-web-app/actions/workflows/ci.yml) installs YottaDB r2.02, checks out the pinned MIOWS revision, prepares an isolated database, compiles all application routines and executes KAITEST. The recent fixed-length download implementation passed this gate. It does not run full end-to-end HTTP or physical-device tests.

Run locally in a disposable M-mode test environment with both routine paths:

```sh
for routine in routines/*.m; do
    "$ydb_dist/mumps" "$routine" || exit 1
done
yottadb -run KAITEST
```

Expected marker: Helper tests passed.

## Manual acceptance
Use a fresh dedicated database, M-mode and the pinned MIOWS revision. Compile every routine and run KAITEST before opening the listener. No real-device compatibility claim until these pass.

- Browser layouts: desktop root shows owner sign-in, KaiOS root shows numeric pairing; explicit /phone and /desktop routes; phone session cannot expose owner controls or /pair-state. Test a leading-zero eight-digit code and a failed/expired code (same form, clear error). Pairing code appears automatically for an owner with no active phone sessions, is not replaced by desktop refresh while valid, and is hidden after redemption when polling updates. New code invalidates the previous code. Status counts confirmed valid phone sessions, not live connectivity. Polling must not create or expose a code.
- Login: missing/wrong owner key, valid key, 10-attempt throttle, no cookie on failures; owner creates eight-digit code; wrong five attempts invalidate it; expiry, reuse and simultaneous redemption; sign out and reject revoked cookie.
- Verify HTTPS Secure/HttpOnly/SameSite cookie; verify no-store response policy at reverse proxy; confirm direct port blocked. Check CSRF failures for pair, upload, removal and logout; reject cross-origin upload and unauthenticated downloads.
- Upload arbitrary binary bytes (including NUL, CR/LF and bytes 128–255), an actual MP3 and a file over the framework scalar threshold; compare downloaded byte count and SHA-256 with original. Verify invalid filenames, missing/empty payload, over-limit size, quota, interrupted requests and concurrent operations. Test a 10 MiB file.
- Search matching filename case-insensitively, empty results, 8-item pagination, special characters and template callable-looking input. Attempt unauthorized owner actions with phone cookie.
- On KaiOS 2.5 and 3.x devices, test 240×320 display, portrait and landscape, D-pad/virtual cursor, native browser Back, keypad entry, search and downloading an MP3 over Wi-Fi and cellular. Check actual saved file and native music playback, plus low-storage behavior and screen-reader/focus visibility where available.
- Test owner removal and upload retry after interruption. Inspect journal and database growth; verify backup and restore. If a deleted file leaves orphaned chunks after a process crash, clean them only offline after inspection.
- Review external catalog integration separately: use authorized downloadable audio sources, verify per-track licenses, avoid arbitrary URL proxying and impose network/size limits.

Known limits: browser may reserve D-pad events, native download prompt varies, no forced storage directory, no range resume, no public catalog, no multi-user isolation, no automated end-to-end HTTP integration CI yet. Shared login throttle is acceptable for a personal instance but may be abused to deny access; put deployment behind appropriate network controls. Rotate owner key and clear sessions offline when needed.

## Phone session and download compatibility

- Pair on an actual phone and confirm the desktop count increases only after the phone successfully requests its library with the session cookie. Disable cookies and verify `/phone?paired=1` explains the missing session. Existing phone sessions are confirmed when they next open the library.
- From a paired phone, select a file and verify `/phone/file/:id` renders an HTML save screen. Select Download file. `/save/:id/:name` must require a session, return an attachment with an explicit filename, application/octet-stream and exact Content-Length, not chunked transfer encoding. HEAD must return headers only. Compare bytes and SHA-256 against the original. Check the native Downloads folder. Test missing cookie, filename with spaces, and a second download on the same connection. Desktop `/file/:id` remains unchanged.
- If the desktop is on localhost, use a reachable HTTPS origin on the phone (not localhost). For isolated LAN HTTP testing only, start with KAI_INSECURE_LOCAL=1; do not disable Secure cookies on an internet deployment.


## Byte integrity

Upload a known-good authorized MP3 and a synthetic binary file including NUL and bytes above 127. Download through both routes. Copy the received file back through a trusted method if the phone cannot calculate hashes.

```sh
wc -c original.mp3 downloaded.mp3
sha256sum original.mp3 downloaded.mp3
cmp original.mp3 downloaded.mp3
```

Lengths and hashes must match and cmp report no difference. Verify HEAD has no body, unauthorized requests cannot get bytes, and test near the scalar-body threshold and 10 MiB limit.

## Device result record

| Field | Record |
| --- | --- |
| Phone model / firmware / browser | |
| Display / navigation | |
| App commit / MIOWS revision | |
| HTTPS or isolated LAN | |
| Code accepted and cookie confirmed | |
| Library / save page visible | |
| Native prompt / saved location | |
| Byte count / hash | |
| Native playback | |
| Notes / pass-fail | |

Record results before claiming support for a specific device.

## Cookie-free mode

With browser cookies disabled, pair using Compatibility mode, list/search/paginate and select a file, then GET/HEAD its ticket URL without cookies. Compare bytes. Test invalid/expired/wrong-file/replaced tickets, expired sessions, logout, direct owner route attempts, and rejection of the form token as a cookie. Verify no library session token appears in URLs, no proxy ticket URLs are logged, and no response is cached. Helper tests cover token mode, ticket scope/replacement and expiry; real-device/native download and network tests remain manual.
