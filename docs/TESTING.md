# Acceptance checklist

Use a fresh dedicated database, M-mode and the pinned MIOWS revision. Compile every routine and run KAITEST before opening the listener. No real-device compatibility claim until these pass.

- Login: missing/wrong owner key, valid key, 10-attempt throttle, no cookie on failures; owner creates eight-digit code; wrong five attempts invalidate it; expiry, reuse and simultaneous redemption; sign out and reject revoked cookie.
- Verify HTTPS Secure/HttpOnly/SameSite cookie; verify no-store response policy at reverse proxy; confirm direct port blocked. Check CSRF failures for pair, upload, removal and logout; reject cross-origin upload and unauthenticated downloads.
- Upload arbitrary binary bytes (including NUL, CR/LF and bytes 128–255), an actual MP3 and a file over the framework scalar threshold; compare downloaded byte count and SHA-256 with original. Verify invalid filenames, missing/empty payload, over-limit size, quota, interrupted requests and concurrent operations. Test a 10 MiB file.
- Search matching filename case-insensitively, empty results, 8-item pagination, special characters and template callable-looking input. Attempt unauthorized owner actions with phone cookie.
- On KaiOS 2.5 and 3.x devices, test 240×320 display, portrait and landscape, D-pad/virtual cursor, native browser Back, keypad entry, search and downloading an MP3 over Wi-Fi and cellular. Check actual saved file and native music playback, plus low-storage behavior and screen-reader/focus visibility where available.
- Test owner removal and upload retry after interruption. Inspect journal and database growth; verify backup and restore. If a deleted file leaves orphaned chunks after a process crash, clean them only offline after inspection.
- Review external catalog integration separately: use authorized downloadable audio sources, verify per-track licenses, avoid arbitrary URL proxying and impose network/size limits.

Known limits: browser may reserve D-pad events, native download prompt varies, no forced storage directory, no range resume, no public catalog, no multi-user isolation, no automated integration CI yet. Shared login throttle is acceptable for a personal instance but may be abused to deny access; put deployment behind appropriate network controls. Rotate owner key and clear sessions offline when needed.
