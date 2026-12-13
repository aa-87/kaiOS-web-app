# Architecture and developer guide

[Back to README](../README.md) · [Deployment](DEPLOYMENT.md) · [Testing](TESTING.md)

## Design

MUMPS/YottaDB backend, MIOWS registration hook, MIOTPL SSR and separate desktop and phone templates. The phone does not need JavaScript. Browser identification controls presentation, not authorization. The workspace has an owner role and read-only phone role.

| Source | Responsibility |
| --- | --- |
| routines/KAIAPP.m | Startup, registration, browser selection, SSR |
| routines/KAIAUTH.m | OS randomness, pairing, sessions, CSRF |
| routines/KAIFILE.m | Validation, search, upload, download, removal |
| routines/KAITEST.m | Helper tests |
| templates/desktop-login.html, desktop-home.html | Desktop UI |
| templates/phone-login.html, phone-home.html, phone-file.html | Phone UI |
| templates/message.html | Notices |
| public/desktop.css, public/phone.css | Browser-specific CSS |
| public/upload.js, public/pair.js | Desktop uploads and pairing status |

Legacy login/home templates and style.css remain; current home routing selects the device-specific templates.

## Routes

| Method | Path | Access / behavior |
| --- | --- | --- |
| GET | / | Automatic UA selection; phone sessions always compact |
| GET | /desktop | Owner dashboard/login; phone session remains compact |
| GET | /phone | Compact login/library |
| POST | /login | Owner key or pairing code |
| POST | /pair | Owner + CSRF; replace code |
| GET | /pair-state | Owner only; status, remaining seconds, confirmed count |
| POST | /logout | Session + CSRF |
| POST | /upload?name=... | Owner + X-Kai-Csrf; raw octet-stream body |
| GET | /file/:id | Authenticated chunked attachment |
| GET | /phone/file/:id | Authenticated save page |
| GET / HEAD | /save/:id/:name | Authenticated fixed-length attachment |
| POST | /remove/:id | Owner + CSRF |
| GET | /public/... | Static assets |

MIOWS also registers default routes. Review its configuration before deployment. The numeric ID selects stored content; the friendly filename segment is not a filesystem path.

## Pairing lifecycle

```mermaid
sequenceDiagram
 participant D as Desktop
 participant S as Server
 participant P as Phone
 D->>S: Authenticated dashboard
 S-->>D: Eight-digit code
 P->>S: POST /login with code
 S-->>P: 303 + session cookie
 P->>S: GET /phone?paired=1 with cookie
 S-->>P: Library; mark session confirmed
 D->>S: GET /pair-state
 S-->>D: Confirmed session count
```

Codes last 300 seconds, allow five guesses and are consumed on successful session issuance. Shared login throttle allows ten attempts per minute, reset on success. Session and CSRF tokens come from /dev/urandom. Sessions last 604800 seconds.

Cookies use HttpOnly, SameSite=Lax and Secure unless explicitly configured for insecure local testing. Owner operations validate roles and CSRF independently. No credentials in URLs; paired=1 is only a diagnostic hint.

The desktop polls every three seconds. The count represents confirmed unexpired phone sessions, not live connections. Existing phone sessions become confirmed on their next authenticated library request.

## Storage and binary transport

All private app state resides under ^KAI; MIOWS retains separate globals.

| Subtree | Data |
| --- | --- |
| ^KAI("seq") | Numeric file ID sequence |
| ^KAI("meta",id,...) | Filename, byte size, chunk count |
| ^KAI("data",id,chunk) | Binary content in records up to 2048 bytes |
| ^KAI("pending") | Interrupted-upload cleanup marker |
| ^KAI("session",token,...) | Role, CSRF, expiry, confirmation |
| ^KAI("pair",...) | Code, expiry, attempts |
| ^KAI("login",...) | Login throttle |

Uploads iterate MIOHTTP body chunks, split records, verify total bytes and publish metadata in a transaction. Quotas and file operations use locks. Unpublished interrupted data can be cleaned by the next upload. No deduplication or recycle bin.

Desktop downloads use STREAMBEGIN/STREAMWRITE/STREAMEND with MIME derived from the file extension. Phone downloads sum stored chunk lengths before sending an explicit Content-Length, application/octet-stream and attachment filename. They write bounded raw chunks via MIOSOCK and rely on the pinned MIOHTTP RESP header merge contract. HEAD sends headers only. Range/resume is not implemented.

## Template and security boundaries

MIOTPL supports callable-looking values even with escaped interpolation. Validate all user-controlled context, use application-owned template names and avoid raw context dumps. See [MIOWS template security](https://github.com/aa-87/MIOWS/blob/main/docs/TEMPLATE-CONTEXT.md).

The phone uses ordinary links/forms, no privileged storage APIs or client-side binary buffering. Desktop scripts send one File object at a time and poll status. For future authorized catalog integration, avoid arbitrary remote URL fetching and preserve licensing, bounded processing and role checks.

## Optional cookie-free phone path

KAICOMP uses a separately marked phone-only session (30-minute absolute expiry) and carries its opaque token in POST form bodies, not URLs. Normal cookie authentication rejects these sessions. The initial library renders directly after validated pairing; a subsequent authenticated POST confirms the session for desktop status. POST /phone/compat supports list, file and logout. GET/HEAD /phone-ticket/:id/:name?ticket=... accepts a separate random file-scoped bearer capability, at most five minutes and never beyond its parent session. Only the current ticket per form session is valid, permitting native HEAD and GET/retry. Revocation and expired-session cleanup remove the ticket. Ticket URLs are sensitive; HTTPS, no-store, no-referrer, and disabled proxy URL logging are required. Existing owner and cookie phone paths are unchanged.
