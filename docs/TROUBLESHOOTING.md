# Troubleshooting

[Back to README](../README.md) · [Deployment](DEPLOYMENT.md)

Identify the failing stage: reach site, enter code, retain session, list files, open save screen, receive bytes or play locally.

| Symptom | Next check |
| --- | --- |
| Phone cannot open site | Reachability, DNS, firewall, TLS, wrong address |
| Desktop UI on phone | Open /phone explicitly |
| Code rejected | Expired, used, replaced, wrong digits, leading zero or guess limit |
| Code accepted but login returns | Missing cookie; check HTTPS, origin, cookie setting |
| Desktop not reporting paired | Session not confirmed or poll delayed |
| Empty library | Search filter, no successful upload, different database |
| File visible but save page fails | Session, routing, stale templates, metadata |
| Save page visible but no prompt | Native download handling, network, free storage |
| Saved file won't play | Audio compatibility or incomplete bytes |
| Desktop upload fails | Filename, size, quota, authorization, proxy limits |

## Reach the same backend

Use the same scheme, hostname and port on both devices. Localhost on the phone refers to the phone itself, not the computer. Prefer HTTPS. Two server instances with different global directories have separate libraries and sessions. Never copy tokens between browsers.

## Pairing and cookies

After successful pairing, the server redirects to /phone?paired=1 with a session cookie. If that cookie is missing, a diagnostic message appears. Enable cookies, use the same address, generate a new code. The paired-session count only increases once the phone accesses its library with the cookie.

For isolated LAN HTTP tests only, set KAI_INSECURE_LOCAL=1 before starting. On public deployments use HTTPS and Secure cookies. Check phone clock and certificate trust; do not disable TLS validation.

Refresh the desktop if its pairing information is stale. New code replaces the previous one.

## Download diagnosis

1. Confirm Connected and a filename on the phone.
2. Select the file. /phone/file/:id should render name, size and Download file.
3. Select Download file. /save should deliver an attachment with known Content-Length.
4. Check native Downloads/file manager and available space even if there is no prompt.
5. Test with a small known-good MP3, then compare original and received byte lengths/hashes.

If step 2 fails, investigate routing and authorization. If step 2 succeeds but step 3 fails, investigate native browser download support and framing. The website cannot force a system save prompt or storage location.

## Server and updates

Verify both routine paths, M-mode, current commit and database. Check [CI](https://github.com/aa-87/kaiOS-web-app/actions) for compilation/helper results. Restart from the repository root after updates and inspect MIOTPL cache if templates remain stale. Never delete library globals for a template refresh.

After partial upload failure, refresh before retrying; duplicate uploads create duplicate files. Inspect disk, database record sizes, body limits and timeouts if larger files fail.

## Report an issue

Use [GitHub Issues](https://github.com/aa-87/kaiOS-web-app/issues). Include app commit, MIOWS revision, YottaDB version and character mode, phone model/firmware/browser, HTTP isolated LAN versus HTTPS, exact failure stage, file extension/size and sanitized logs or screenshots. Do not include keys, pairing codes, session tokens, private filenames, raw global dumps or private network details.

## If the phone accepts the code but never retains cookies

Generate a fresh code on the desktop, open /phone, select Compatibility mode (no cookies), enter the code and Connect. The library should render directly in the login POST response. Use its Search, file, Back to my files and Refresh files buttons, not the browser's address bar. The 30-minute session is read-only and cannot be used as an owner or regular cookie session. A file-specific link expires after five minutes at most; selecting another file replaces it. If the link expires, return to the library and select the file again. Closing the page or navigating away may require a new code. Sign out revokes the session and its ticket.

Keep HTTPS for remote use. Disable proxy/access logs for URLs containing tickets, do not share links, and prevent caching. This mode avoids the cookie dependency; the phone still controls native downloads.
