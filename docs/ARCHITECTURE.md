# Architecture — 2.0

MIOWS handles HTTP; MIOTPL renders desktop and compact phone HTML. The business logic remains MUMPS. KAIPBKDF implements PBKDF2-HMAC-SHA256 with 600,000 iterations in M, reusing precomputed inner and outer SHA-256 contexts from MIOWS MIOSHA256 (also used in MIOOS). YottaDB's built-in $ZBITXOR combines byte strings prefixed with the unused-bit count. The stored KDF identifier, ASCII hex salt bytes and lowercase hex digest remain compatible by design. Passwords are counted byte strings, not shell arguments. Random salts and tokens are obtained from the OS. No plaintext password storage.

## State

| Global | Purpose |
| --- | --- |
| ^KAI2("account",username,...) | Salt, password hash, KDF version, quota |
| ^KAI2("lib",username,"meta",id,...) | Filename, size and chunk count |
| ^KAI2("lib",username,"data",id,chunk) | Binary bytes, bounded records |
| ^KAI2("lib",username,"seq") | Per-account sequence |
| ^KAI2("session",token,...) | Role, account, expiry, CSRF or form mode |
| ^KAI2("pair",username,...) | Current pairing code and expiry |
| ^KAI2("code",code) | Globally unique active code index |
| ^KAI2("ticket",token,...) | Session and file-specific download capability |
| ^KAI2("rate",...) | Bounded-window authentication throttles |

All file IDs are relative to an account. Resolve the account from a validated session or ticket, never request parameters. Per-account locks protect storage/quota operations. Phone form tokens cannot authenticate cookie routes. Pairing code redemption consumes the code under a lock. Download ticket validation checks its parent session and file ID. The account is then passed explicitly to the binary sender.

## Routes

GET /signup, POST /signup: create an account. GET /desktop, POST /login: owner login/dashboard. GET /phone, POST /login with phone view: pair directly into cookie-free library. POST /phone/compat: list, search, file detail and logout using hidden session token. GET/HEAD /phone-ticket/:id/:name: short-lived file ticket. POST /upload and /remove/:id: owner and CSRF. GET /file/:id: authenticated desktop download. /pair and /pair-state are account scoped. Legacy cookie download routes remain authenticated and account scoped.

UTF-8 filenames are validated bytewise in M mode. Dollar signs are rejected because MIOTPL supports callable context values; path separators and controls are also rejected. Headers use ASCII fallback plus RFC 5987-style UTF-8 percent-encoded filename. Older phones may use the fallback. URLs are percent encoded. No client filename becomes a filesystem path.

Uploads use MIOWS bounded body iteration, a 100,000,000-byte limit, per-account quota checks and transactional metadata publication. Phone downloads use explicit length and bounded raw writes; desktop retains existing chunked path. No Range/resume.

This is a beta multi-user design, not audited production authorization. Shared global pairing/login throttles intentionally limit brute force but can affect other users; replace with robust edge/per-client abuse controls before broad public deployment.
