# Architecture — 2.0

MIOWS handles HTTP; MIOTPL renders desktop and phone HTML. All application logic remains MUMPS. New accounts use the MIOOS formula SHA256(salt + colon + password), via MIOSHA256, with a securely generated 32-byte random salt. The stored method is sha256-salt-v1. Existing PBKDF2 accounts retain their original verification path and convert only after successful authentication; the first login may still be slow. No account or library data is deleted. Single-pass salted SHA-256 is weaker against offline password cracking and should be limited to private testing; adopt an audited password KDF before public or commercial deployment.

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
