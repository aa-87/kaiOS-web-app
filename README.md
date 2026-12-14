# Pocket Transfer
## - TODO -
```
1- Arabic file names
2- increase 10 MB limit

```

**Big sound. Small phone.**

Your music belongs with you — even when your phone isn't a smartphone.

Pocket Transfer is a self-hosted, browser-based file library built for flip phones. Upload music from your computer. Connect your phone with eight digits. Browse and download your files through its own browser. No companion app, USB cable, Bluetooth setup or third-party cloud account is required by Pocket Transfer.

[![KaiOS regression tests](https://github.com/aa-87/kaiOS-web-app/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/aa-87/kaiOS-web-app/actions/workflows/ci.yml) ![Backend](https://img.shields.io/badge/backend-MUMPS-7951ef) ![Rendering](https://img.shields.io/badge/rendering-MIOTPL%20SSR-167b68) ![Phone JavaScript](https://img.shields.io/badge/phone%20JavaScript-none-7951ef)

[Quick start](#quick-start) · [User guide](docs/USER-GUIDE.md) · [Deployment](docs/DEPLOYMENT.md) · [Troubleshooting](docs/TROUBLESHOOTING.md) · [Architecture](docs/ARCHITECTURE.md)

![Illustrated Pocket Transfer workflow: computer, eight-digit pairing and flip phone](docs/images/workflow.svg)

*Illustration of the intended workflow, not a device screenshot.*

## A little less smartphone. A lot more music.

Flip phones are great for keeping life simple. Getting files onto one is not always so simple. Pocket Transfer is designed around that gap: a colorful desktop workspace on one side and a small, keypad-friendly library on the other.

| 01 — Add your music | 02 — Connect your phone | 03 — Take it with you |
| --- | --- | --- |
| Choose files in your computer browser. Upload them to your private library. | Open the same website on your phone. Enter the eight-digit code from your desktop. | Search your files, choose a track and save it through the phone's browser. |

Once a file is saved successfully, play it using your phone's compatible native player. No streaming subscription or continuous server connection is needed for local playback.

## Two screens. One library.

| Desktop browser | KaiOS / compact browser |
| --- | --- |
| Vibrant purple, mint and yellow dashboard | High-contrast layout designed around 240 × 320 |
| Owner sign-in with a server-generated key | Eight-digit pairing, no owner key to type |
| Batch selection and sequential upload | Ordinary links and forms; no phone-side JavaScript |
| Upload progress and automatic refresh after successful batches | Filename search and paginated results |
| Pairing countdown and confirmed-session status | Dedicated save screen and native browser downloads |
| Manage and remove files | Read-only access to the shared library |

The backend detects KaiOS in the user agent. Use **/desktop** or **/phone** explicitly to test either layout. Phone-role sessions always receive the compact interface.

## Why Pocket Transfer?

- **Feature phones first.** Separate SSR templates, small result lists, visible focus and native navigation. Not a desktop SPA squeezed onto a tiny display.
- **Eight digits.** Short-lived, single-use pairing replaces complicated phone login.
- **Your library, your server.** Files reside in your YottaDB instance; the application requires no third-party identity or storage service.
- **Pure MUMPS backend.** Built on [MIOWS](https://github.com/aa-87/MIOWS), MIOTPL templates and bounded binary storage.
- **Music first, files too.** Transfer authorized audio and other files. Search your uploaded library. External music discovery and conversion are planned, not implemented.

## Quick start

Requirements: Linux, YottaDB (CI targets r2.02), Git, OpenSSL for initial key generation, and a dedicated development database.

```sh
git clone https://github.com/aa-87/kaiOS-web-app.git
cd kaiOS-web-app
mkdir -p vendor
git clone https://github.com/aa-87/MIOWS.git vendor/MIOWS
git -C vendor/MIOWS checkout 89eddb3a664b3e3e8f6f957beb4a71d4b0511555

# Use a dedicated, previously prepared YottaDB environment.
export ydb_chset=M
source /opt/yottadb/current/ydb_env_set
export ydb_routines="$PWD/routines $PWD/vendor/MIOWS/routines $ydb_routines"

# First setup only: save the key securely outside the repository.
export KAI_OWNER_KEY="$(openssl rand -hex 32)"
printf '%s\n' "$KAI_OWNER_KEY"

# Isolated local HTTP testing ONLY.
export KAI_INSECURE_LOCAL=1
yottadb -run serve^KAIAPP
```

Open http://127.0.0.1:9080/desktop on your computer. Enter the owner key. On the phone, use a reachable address, not localhost. The native listener binds by port, not interface: firewall it before starting.

**For remote deployment use HTTPS.** Unset the local test flag, use a trusted TLS reverse proxy and block direct external access to port 9080. Read the [deployment guide](docs/DEPLOYMENT.md).

Already running Pocket Transfer? Reuse your existing key and database. No re-upload or key regeneration is needed for routine updates.

## Current limits

| Item | Current implementation |
| --- | --- |
| Workspace | One owner, shared private library |
| Phone access | Read-only; search and download |
| File size | 10 MiB maximum |
| Library | 100 files or 200 MiB maximum |
| Files per page | 8 |
| Pairing | 8 digits, 5 minutes, 5 guesses, single use |
| Sessions | 7 days unless revoked earlier |
| Music discovery | Uploaded filename search only |
| Compatibility | Designed for KaiOS; physical-device validation in progress |

Playback depends on supported formats/codecs. Save prompts and storage locations are managed by the browser/OS. Range/resume, phone uploads, independent multi-user libraries and external catalog integrations are not yet implemented.

## Under the hood

```mermaid
flowchart LR
 D[Desktop browser] --> P[HTTPS reverse proxy]
 F[KaiOS browser] --> P
 P --> M[MIOWS]
 M --> T[MIOTPL SSR]
 M --> A[KAIAUTH sessions]
 M --> B[KAIFILE transfers]
 A --> Y[(YottaDB)]
 B --> Y
```

Pocket Transfer demonstrates MUMPS-powered routing, SSR, authentication, search and binary downloads without an additional Node.js or Python application runtime.

## Documentation

| Guide | Contents |
| --- | --- |
| [User guide](docs/USER-GUIDE.md) | Upload, pair, search, save |
| [Deployment](docs/DEPLOYMENT.md) | Environment, TLS, updates, backups |
| [Architecture](docs/ARCHITECTURE.md) | Routes, globals, rendering and transfer protocol |
| [Troubleshooting](docs/TROUBLESHOOTING.md) | Cookie, pairing, display and download diagnosis |
| [Testing](docs/TESTING.md) | Compilation, helper tests and device acceptance |
| [Roadmap](docs/ROADMAP.md) | Current scope and proposed milestones |
| [Marketing kit](docs/MARKETING.md) | Product positioning, launch copy and outreach |

## Project status

The desktop upload flow has been reported working by the project owner. The implementation introducing confirmed phone sessions and fixed-length downloads passed its [GitHub Actions compilation and helper tests](https://github.com/aa-87/kaiOS-web-app/actions). That does not establish full network, physical-device or security validation.

Interested in simpler phones, independent music, self-hosting or MUMPS? Try the project in an isolated environment and share device results through [GitHub Issues](https://github.com/aa-87/kaiOS-web-app/issues).

Transfer only files you own or are authorized to download and share. Pocket Transfer is an independent project, not affiliated with KaiOS Technologies.

## Cookie-free compatibility mode

If the phone accepts the code but fails to return a session cookie, generate a new code, select Compatibility mode on /phone and connect. This optional read-only mode uses POST forms for navigation without cookies or JavaScript. It expires after 30 minutes; reopening the site may require pairing again. Download links use a separate file-scoped bearer ticket valid for up to five minutes, not the library session token. Do not share links; deploy with HTTPS, no caching and no URL logging on the proxy. Normal desktop and phone cookie sessions remain unchanged. Real-device validation is still required.
