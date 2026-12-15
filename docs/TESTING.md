# Testing — 2.0

CI checks uploader JS syntax, compiles routines and runs KAITEST in an isolated M-mode database with a 15-minute timeout. Tests cover an independently calculated salted SHA-256 vector, salt validation, stored digest, distinct salts, correct and wrong passwords, and unknown hash methods. A short legacy PBKDF2 vector is retained; full-cost legacy migration requires separate acceptance testing.

## Acceptance checks

- Signup, duplicate username, invalid password, correct and wrong login, independent account cookies, expired session, logout.
- Two accounts with overlapping numeric file IDs and distinct bytes: each lists only its own names, downloading a guessed ID returns only its own file or 404, deletion cannot affect the other account, and quotas are independent.
- Pair both accounts concurrently, verify unique codes, correct library, one-use/expiry, confirmed session counts and replacement. Form token cannot become desktop cookie. Test expired, wrong-file, replaced and revoked tickets.
- Upload 200-character ASCII name, Arabic, punctuation, 255-byte boundary, malformed UTF-8, dollar signs, path separators and CR/LF. Check escaped HTML, URL encoding and safe attachment headers.
- Upload/download 100,000,000 bytes and reject 100,000,001; check proxy and app limits, interruptions and quota. Compare SHA-256 and exact byte counts for both download paths; HEAD must be bodyless.
- Verify phone 240 × 320 layout, focus, no compatibility checkbox, native downloads and playback.
- Verify HTTPS, Secure desktop cookies, no-store, no-referrer, no credentials/tickets in logs, throttles, cross-site requests and resource limits.

Helper tests are not equivalent to full HTTP or physical-device acceptance. Do not expose to untrusted public users until those checks and security review pass.

- Signup and login with same-origin Fetch Metadata and an opaque Origin or rewritten upstream Host; reject cross-site and same-site submissions, and verify legacy Origin matching and missing-header compatibility. Exercise the actual form in a desktop browser behind the deployment proxy. Check that ticket pages still use no-referrer.
