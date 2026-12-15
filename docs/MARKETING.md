# Pocket Transfer — marketing kit

[Back to README](../README.md) · [Roadmap](ROADMAP.md)

Reusable messaging for a self-hosted project. Distinguish implemented functionality from device-validation work and future plans.

## Brand direction

**Name:** Pocket Transfer

**Primary tagline:** Big sound. Small phone.

Supporting lines:
- Your music. Your phone. Your way.
- Two devices. One private library.
- A little less smartphone. A lot more music.
- Eight digits. No cables. Your own library.

**Positioning:** A colorful desktop-to-feature-phone file transfer experience for people who prefer simpler devices and control their own music collection.

**Tone:** Direct, practical, warm and enthusiastic. Short sentences. Describe user actions before implementation details.

**Visual identity:** Black #090909, red #be151f, white #fafafa. Use the [workflow illustration](images/workflow.svg) for conceptual material. Capture actual desktop and phone screens for product demonstrations; label mockups as illustrations. Never show live credentials.

## Who it is for

| Audience | Message |
| --- | --- |
| Feature-phone users | Put your music on your phone without a companion app |
| Digital minimalists | Keep your phone simple without giving up your collection |
| Self-hosting enthusiasts | Run your own library without a third-party account |
| MUMPS developers | Explore SSR and binary transfer using MIOWS |
| Independent music listeners | Transfer music you own or are allowed to save |

## Landing page copy

### Big sound. Small phone.

You don't need a smartphone to enjoy your music. Pocket Transfer connects your computer to your flip phone through the browser.

Upload your files. Enter eight digits on your phone. Open your library and save your music.

No companion app. No complicated phone password. No third-party cloud account required by the software.

**Primary CTA:** Explore Pocket Transfer on GitHub.

**Secondary CTA:** See how it works.

### Built for small screens.

A bright, modern desktop dashboard. A compact phone interface made for directional keys, tiny displays and limited resources. One library behind both.

### Your music stays yours.

Run your own server. Manage your own files. Download the recordings you have permission to transfer. Pocket Transfer is designed for a private account library.

## Short descriptions

**One line:** A self-hosted music and file transfer app for KaiOS and feature phones, built with MUMPS.

**Short paragraph:** Pocket Transfer makes it easier to move music from a computer to a flip phone. Upload files in your browser. Pair the phone with eight digits. Browse and save music through a compact interface. Built with MUMPS, YottaDB and MIOWS SSR.

**Developer version:** Pure-MUMPS backend, MIOTPL SSR, opaque sessions, bounded binary storage and separate desktop/KaiOS interfaces. No required JavaScript on the phone or separate Node.js application server.

## Reddit: feature phones / digital minimalism

**Title:** I built a browser-based music transfer app for flip phones

I like the simplicity of flip phones. Getting music onto them should be simple too.

I built Pocket Transfer. Upload music from your computer. Enter an eight-digit code on your phone. Then browse and download your files through the phone's browser.

It is self-hosted. The phone interface has no JavaScript. Desktop uploads are working, and I am testing the download experience on KaiOS hardware.

I would love feedback from people using flip phones. Especially how you currently transfer music.

https://github.com/aa-87/kaiOS-web-app

## Reddit: programming / self-hosting

**Title:** A MUMPS-powered SSR web app for transferring music to KaiOS flip phones

I wanted to build something useful for a 240 × 320 screen. No SPA. No heavy JavaScript on the phone.

Pocket Transfer uses my MIOWS web server, MIOTPL SSR and YottaDB. The desktop uploads files. The phone pairs with eight digits and opens a read-only library. Files are stored and delivered in bounded binary chunks.

The goal is to make file transfer easy for devices that are usually overlooked by modern web applications.

The project is still early. Feedback and real-device testing are welcome.

https://github.com/aa-87/kaiOS-web-app

Follow each community's self-promotion rules. Disclose that you are the developer. Avoid duplicate submissions.

## Email to the MUMPS community

**Subject:** A small KaiOS web app built entirely on MIOWS

Hi,

I have been working on a small web app for flip phones.

It is called Pocket Transfer. It lets you upload music from your computer and connect a phone using eight digits.

The backend is MUMPS. The pages are rendered using MIOTPL. The phone does not require any JavaScript.

I would love to hear your feedback, especially on the MIOWS integration and file streaming.

https://github.com/aa-87/kaiOS-web-app

Thank you.

## Demo video outline (30–45 seconds)

| Scene | On-screen copy |
| --- | --- |
| Real flip phone and computer | Big sound. Small phone. |
| Upload a permitted MP3 | Add your music. |
| Show sample code | Connect in eight digits. |
| Open library | Two devices. One library. |
| Save and play on tested hardware | Take your music with you. |
| Repository URL | Explore Pocket Transfer |

Show successful downloads/playback only after reproducing on the demonstrated device. Until then label the save portion as a preview. Blur credentials and use original or licensed music.

## Launch checklist

Verify physical pairing, download and playback; record device/firmware. Capture credential-free screenshots. Publish a short demo and link the user guide. Share with relevant communities and ask for device reports. Prioritize reliability over expanding features.

## Claims guide

Current: self-hosted, pure-M backend, SSR, eight-digit pairing, desktop upload, filename search, no required phone JavaScript. Qualify: designed for KaiOS, native download varies. Compile/helper CI passed for recent code, not full network or security validation.

Not current: external music catalog, universal compatibility, automatic conversion, multi-user cloud service, automatic SD-card management, resumable downloads.

Independent project, not affiliated with KaiOS Technologies. Respect copyright and platform terms.

## Pocket Transfer 2.0

Your music. Your account. Your phone. Create a private library, upload files up to 100 MB and pair with eight digits. The black-and-red design keeps the phone experience simple. Multi-user features are undergoing acceptance testing; no paid service or universal device support is claimed.
