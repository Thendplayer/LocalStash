<p align="center">
  <img src="assets/hero.png" alt="LocalStash: stash it on this device, pick it up on the next one. Text, links, photos and files." width="100%">
</p>

<p align="center">
  <img alt="Docker: amd64 and arm64" src="https://img.shields.io/badge/Docker-amd64%20%7C%20arm64-C94B41?style=for-the-badge&logo=docker&logoColor=white">
  <img alt="Installable PWA" src="https://img.shields.io/badge/PWA-installable-F08A84?style=for-the-badge&logo=pwa&logoColor=white">
  <img alt="Built with Go and SQLite" src="https://img.shields.io/badge/Go%20%2B%20SQLite-one%20binary-C94B41?style=for-the-badge&logo=go&logoColor=white">
  <img alt="Self-hosted" src="https://img.shields.io/badge/Self--hosted-your%20data-F08A84?style=for-the-badge">
</p>

<p align="center">
  <b>A private drop box for your own devices.</b><br>
  Stash text, links, photos and files on your own server, then pick them up whenever you like.
</p>

<p align="center">
  <a href="#-how-it-works">How it works</a> ·
  <a href="#-features">Features</a> ·
  <a href="#-quick-start">Quick start</a> ·
  <a href="#%EF%B8%8F-settings">Settings</a> ·
  <a href="#-security">Security</a> ·
  <a href="#-day-to-day">Day to day</a>
</p>

---

Most sharing tools need both devices switched on at the same moment. LocalStash doesn't. Your server
keeps the stash, so the phone you sent it from can be off long before the laptop wakes up.

## 🧭 How it works

<table>
  <tr>
    <th width="33%">1. Stash it</th>
    <th width="33%">2. Switch off</th>
    <th width="33%">3. Pick it up</th>
  </tr>
  <tr>
    <td align="center"><img src="assets/1-stash.png" alt="New stash screen with a note, two photos and the lifetime choices" width="250"></td>
    <td align="center"><img src="assets/2-switch-off.png" alt="Stashed. Safe to switch off." width="250"></td>
    <td align="center"><img src="assets/3-pick-up.png" alt="Inbox on another device with new stashes from a laptop and a tablet" width="250"></td>
  </tr>
  <tr>
    <td align="center">Paste text, add files or take a photo, and choose how long it lives.</td>
    <td align="center">LocalStash tells you when everything has arrived.</td>
    <td align="center">Open it on any other device. What's new is marked.</td>
  </tr>
</table>

## ✨ Features

- **Text, links, photos and files**, mixed in one stash. Up to 2 GB per file by default, and you can raise it.
- **Uploads that resume.** If the connection drops, the upload carries on from where it stopped.
- **Public links** for anyone without the app: download-only, and you can revoke them at any time.
- **Installs like an app** from Chrome or Firefox on Android, and from Chrome or Edge on a computer.
- **In Android's Share menu** when installed from Chrome.
- **Light and dark**, following your device.

### Every stash has a lifetime

| Lifetime | What happens |
|---|---|
| 👁️ **Once** | Gone after it's opened once. Whoever opens it has 15 minutes to save it. |
| ⏱️ **24 h** | Gone a day after you stash it. |
| 📅 **1 week** | Gone after 7 days. This is the default, and you can change it. |
| ♾️ **Forever** | Stays until you delete it. |
| 🎛️ **Custom** | Any duration or date, a number of opens, or both. |

Expired stashes and their files are deleted from the server automatically.

<p align="center">
  <img src="assets/desktop.png" alt="LocalStash on a computer: the inbox on the left and an open stash with photos on the right" width="88%">
</p>

<table align="center">
  <tr>
    <td align="center"><img src="assets/public-link.png" alt="Public link page titled Shared with you, with download buttons" width="250"></td>
    <td align="center"><img src="assets/dark-mode.png" alt="The inbox in dark mode" width="250"></td>
  </tr>
  <tr>
    <td align="center">What people see when you share a link</td>
    <td align="center">Dark mode</td>
  </tr>
</table>

## 🚀 Quick start

You need Docker with Compose on an `amd64` or `arm64` Linux machine. The program is already built, so
Docker only packs it into a small image.

**1.** Download this repository (**Code > Download ZIP**) and unpack it.

**2.** In that folder, create an empty `data` folder and this `compose.yaml`:

```yaml
services:
  localstash:
    build: .
    image: localstash-v2:latest
    container_name: localstash
    restart: unless-stopped
    user: "1000:1000"            # the owner of ./data (run `id` to see yours)
    environment:
      PUBLIC_URL: https://stash.example.com
    ports:
      - "127.0.0.1:8080:8080"
    volumes:
      - ./data:/data
    read_only: true
    tmpfs:
      - /tmp
    cap_drop:
      - ALL
    security_opt:
      - no-new-privileges:true
```

**3.** Start it, then find your one-time setup code in the logs:

```sh
docker compose up -d --build
docker compose logs localstash
```

**4.** Open your address, enter the code, and choose your password. On every other device, just sign in.

> [!IMPORTANT]
> LocalStash needs **HTTPS**, for signing in and for installing it as an app. Put it behind a reverse proxy
> or a tunnel, and set `PUBLIC_URL` to that address. Just trying it out on the same machine? Remove the
> `PUBLIC_URL` line and open `http://localhost:8080`.

## ⚙️ Settings

All of them are optional environment variables, but set `PUBLIC_URL` on any real server.

| Variable | Default | What it does |
|---|---|---|
| `PUBLIC_URL` | none | The address you open, such as `https://stash.example.com`. Used for public links and strict HTTPS. |
| `MAX_FILE_SIZE` | `2GiB` | The largest single file. |
| `CHUNK_SIZE` | `16MiB` | The size of each upload piece, up to `64MiB`. Keep it under your proxy's request limit. |
| `MIN_FREE_SPACE` | `1GiB` | Uploads are refused when the disk would drop below this. |
| `CLIENT_IP_HEADER` | none | The header with the visitor's real IP, such as `CF-Connecting-IP` behind Cloudflare. |
| `TRUSTED_PROXIES` | `auto` | Who may set that header: `auto` (the container's own Docker network), `none`, or a list of IPs. |
| `LOG_LEVEL` | `info` | `debug`, `info`, `warn` or `error`. |
| `TZ` | `UTC` | The time zone, such as `Europe/Madrid`. |

## 🔒 Security

- **One password, separate devices.** Each device has its own session, and you can sign any of them out.
- **Guessing gets slow, fast.** Five wrong passwords lock that address for 15 minutes. Ten from anywhere
  pause every sign-in for 5 minutes. Both double each time, up to 24 hours.
- **Passwords are hashed** with Argon2id, and session tokens are stored only as hashes.
- **A small target.** The container runs without root, and the setup above also makes its system read-only.

> [!NOTE]
> Files aren't encrypted on the server's disk. If that matters to you, use an encrypted disk.

## 🧰 Day to day

**Update:** replace the files in this folder with the new ones, then run `docker compose up -d --build`.
Your stashes stay in `data`.

**Back up:** stop the container and copy the `data` folder. It holds the database and every file.

**Forgot the password?** This signs out every device and prints a new setup code:

```sh
docker exec localstash /localstash reset-password
```

**Is it running?** `/api/health` answers with `"ok":true` and the version.

---

<details>
<summary><b>What's in this repository</b></summary>

<br>

This repository holds the ready-to-run program, not its source code. Version `v2-2026.12.22.1`.

| File | What it is |
|---|---|
| `Dockerfile` | Packs the right program into a minimal image. |
| `localstash-linux-amd64` | The program for Intel and AMD machines. |
| `localstash-linux-arm64` | The program for ARM machines, such as a Raspberry Pi (64-bit). |
| `LICENCE` | LocalStash's own licence (MIT), then those of the open-source parts inside. |

SHA-256 checksums:

```
01a3ae7ccb54b9ea952e2896e23aebd19cce0093d4fe67afec170938b528f66c  localstash-linux-amd64
086e5c397c1a8d1209a6a36704917ef5842a9aae7f68a0e67991b017d9450ebc  localstash-linux-arm64
```

</details>

<p align="center"><sub>Released under the <a href="LICENCE">MIT licence</a>. The open-source parts inside keep their own, listed in the same file.<br>The screenshots show demo content.</sub></p>
