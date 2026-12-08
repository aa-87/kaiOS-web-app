# User guide

[Back to README](../README.md) · [Troubleshooting](TROUBLESHOOTING.md)

Pocket Transfer gives your computer and flip phone access to the same personal library. The desktop manages files; the phone browses and saves them.

## 1. Sign in on the computer

Open the server address followed by /desktop. Enter the 64-character owner key configured by the administrator. This is not the eight-digit phone code. Keep it private and never put it in an address bar.

The dashboard has three sections: Connect, Send and Listen. If no confirmed phone session or valid code exists, the dashboard generates a code automatically.

## 2. Add your music

1. Choose files in the Add your music panel.
2. Select one or more files and select Upload to my library.
3. Wait for each upload. Successful batches refresh the library automatically. If some fail, refresh to see successful uploads before retrying.

Each file must be nonempty and at most 10 MiB; the library holds at most 100 files and 200 MiB. Use ASCII letters, digits, spaces, dots, underscores, dashes and parentheses. Start names with a letter or digit for the desktop picker. Rename unsupported punctuation or accented characters before uploading.

The application does not convert audio. MP3 is a practical first test, but playback depends on your phone.

## 3. Pair the phone

1. Note the address and eight digits in Pair your phone; select New code if needed.
2. Open that same reachable address with /phone at the end. Do not use localhost on the phone.
3. Enter all eight digits, including any leading zero, and select Connect.
4. The library should open. The desktop status should update on its next poll.

Codes expire after five minutes, allow five guesses and are consumed once. New code replaces the previous one. Sessions last seven days; keep cookies enabled. Re-pair if you change the origin and the cookie is unavailable.

A confirmed session means that the browser returned its cookie to the library; it is not an online indicator. Multiple paired phones share the same workspace.

## 4. Find and save files

Use the browser's directional keys or cursor to navigate. Search by part of a filename. Clear the search or select Refresh files to see all files. Results are newest first, eight per page.

Select a file to open Save to phone, then select Download file. Follow the browser's native prompt and look for the saved file in Downloads or the file manager. Specific prompts and save locations depend on firmware. The site does not use privileged APIs to write to an SD card or add music to the native library.

After a successful save, compatible audio can be played locally without contacting the server.

## 5. Manage files and sessions

The desktop owner can remove files. Removal deletes the server copy, not files already saved on a phone. There is no recycle bin. The compact interface does not expose upload or removal controls.

Sign out to revoke that browser's session. Creating another pairing code does not revoke previously paired phones. Contact the administrator if you lose a device.

## Frequently asked questions

**Can I search the whole internet for music?** Not yet. Search covers your uploaded filenames. Authorized catalog integrations are planned.

**Does the desktop browser need to stay open?** No. The server must remain reachable while downloading.

**Will it change the sound quality?** The application does not transcode. Verify byte integrity as described in [Testing](TESTING.md).

**Can I use a smartphone?** A compatible browser can open /phone manually. The compact interface is primarily designed for feature phones.

**Is this a hosted cloud service?** No. It is currently self-hosted software for one private workspace.
