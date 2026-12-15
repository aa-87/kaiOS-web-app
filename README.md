# Pocket Transfer 2.0

**Big sound. Small phone.**

A self-hosted music and file transfer platform for feature phones, built on [MIOWS](https://github.com/aa-87/MIOWS), MIOTPL and YottaDB. Create an account, upload to your own library, and pair a flip phone using eight digits. No phone-side JavaScript or cookies required.

![Workflow illustration](docs/images/workflow.svg)

## Quick start

Use a dedicated Linux/YottaDB environment in M character mode and Git. Password hashing uses the pure M SHA-256 routines already included in MIOWS; no separate crypto helper, compiler or external-call configuration is needed.

```sh
git clone https://github.com/aa-87/kaiOS-web-app.git
cd kaiOS-web-app
mkdir -p vendor
git clone https://github.com/aa-87/MIOWS.git vendor/MIOWS
git -C vendor/MIOWS checkout 89eddb3a664b3e3e8f6f957beb4a71d4b0511555
export ydb_chset=M
source /opt/yottadb/current/ydb_env_set
export ydb_routines="$PWD/routines $PWD/vendor/MIOWS/routines $ydb_routines"
# Only for isolated local HTTP testing:
export KAI_INSECURE_LOCAL=1
yottadb -run serve^KAIAPP
```

Open /signup on the desktop, choose a username and password, sign in and upload. Open /phone on the flip phone and enter the pairing code. The server listens on port 9080. Use a reachable HTTPS origin for remote access; block direct public access to the native listener. See [deployment](docs/DEPLOYMENT.md).

The new version does not require KAI_OWNER_KEY or KAI_SECRET_KEY. It stores new accounts and libraries in ^KAI2; old ^KAI data is left untouched and inaccessible through the new version. No migration is performed.

## Features

| Feature | Current design |
| --- | --- |
| Desktop | Black/red dashboard, signup, login, upload progress, library search/removal, usage statistics |
| Phone | Eight-digit pairing, compact SSR, cookie-free POST navigation, temporary download links |
| File limit | 100 MB (100,000,000 bytes) |
| Default account allowance | 500 MB, 100 files |
| Filenames | Up to 255 UTF-8 bytes, including Arabic; unsafe path/control characters and dollar signs rejected |
| Passwords | MIOOS-style salted SHA-256 via MIOSHA256 |
| Sessions | Desktop 7 days; phone 30 minutes; ticket up to 5 minutes and bounded by session |
| Search | Uploaded filenames only |

The new accounts and authorization paths require CI and end-to-end verification. Physical phone behavior depends on firmware. This is not a production security certification. No billing, password recovery, email verification or external music catalog is included. Transfer only files you are authorized to use.

## Guides

[Deployment](docs/DEPLOYMENT.md) · [Architecture](docs/ARCHITECTURE.md) · [User guide](docs/USER-GUIDE.md) · [Troubleshooting](docs/TROUBLESHOOTING.md) · [Testing](docs/TESTING.md) · [Roadmap](docs/ROADMAP.md) · [Marketing](docs/MARKETING.md)

[GitHub Actions](https://github.com/aa-87/kaiOS-web-app/actions)

## Password hashing and upgrades

New accounts use the MIOOS formula SHA256(salt + colon + password), via MIOSHA256, with a securely generated 32-byte random salt. The stored method is sha256-salt-v1. Existing PBKDF2 accounts retain their original verification path and convert only after successful authentication; the first login may still be slow. No account or library data is deleted. Single-pass salted SHA-256 is weaker against offline password cracking and should be limited to private testing; adopt an audited password KDF before public or commercial deployment.
