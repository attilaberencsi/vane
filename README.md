# Vane with LM Studio

[Vane](https://github.com/ItzCrazyKns/Vane) is a local alternative to Perplexity: it searches the web and lets
your own model write an answer with sources. This repository runs it with Docker Compose against
[LM Studio](https://lmstudio.ai), with scripts for updates, backups and restores.

Tested on Windows 11 with Docker Desktop. Not tested on macOS or Linux.

![Vane software architecture with LM Studio. Yellow boxes mark the settings you can change.](docs/architecture.png)

## You need

- Docker Desktop, running
- LM Studio with its local server started and at least one chat model downloaded
- PowerShell 7
- Git, and about 15 GB of free disk space for the image

## Quick start

```powershell
git clone https://github.com/attilaberencsi/vane.git
cd vane
Copy-Item .env.example .env   # then edit .env if needed
.\setup.ps1
```

Open <http://localhost:3010>, or the port you chose. It listens on this PC only.

## What to adjust

| Setting | File | When |
|---|---|---|
| `VANE_PORT` | `.env` | Port 3010 is taken |
| `LM_STUDIO_BASE_URL` | `.env` | LM Studio uses another port or runs on another machine |
| `VANE_IMAGE` | `.env` | You want to pin a version |
| Search engines | `searxng/settings.yml` | You want other engines |

If you change the LM Studio address after the first start, also check the connection under Settings in Vane.

## Everyday commands

Run from this folder in PowerShell 7.

| Task | Command |
|---|---|
| Install or recreate the container | `.\setup.ps1` |
| Update to the newest build | `.\update.ps1` |
| Switch to a specific version | `.\update.ps1 -Image itzcrazykns1337/vane:v1.12.2` |
| Back up | `.\backup.ps1` |
| Restore a backup | `.\restore.ps1 -File .\backups\<file>.tar.gz` |
| Logs | `docker logs vane` |
| Stop / start | `docker compose stop` / `docker compose start` |

`update.ps1` backs up the data first and rolls back image and data if the new version does not answer.

## What to keep

| Path | Content |
|---|---|
| `docker-compose.yaml` | Container definition |
| `.env` | Your port, image tag, LM Studio address |
| `searxng\settings.yml` | Search engine settings (extra engines enabled) |
| `*.ps1` | Setup, update, backup, restore |
| `backups\` | Data archives. They include `config.json` with any API keys |
| Docker volume `vane-data` | Settings, chat history, uploads |

The volume is marked external, so `docker compose down -v` does not delete it.
Do not use Docker Desktop's "Delete volume" or "Purge data" without a backup.

## Models

- Chat model: pick one under **LM Studio**.
- Embedding model: pick one under **Transformers** (built into Vane). LM Studio returns embeddings in a form
  Vane does not decode correctly.

## Search engines

Vane searches through the SearXNG built into its image. Engines are switched on or off in `searxng\settings.yml`
(`disabled: false` / `true`), followed by `docker compose restart`. Added here: Bing, Yandex, Seznam, Fynd,
Boardreader. Yandex is a Russian service; delete its block if you do not want queries sent there.

For better answers, choose **Balanced** or **Quality** in the chat box instead of Speed. Both take longer.

## Troubleshooting

- **No sources on a simple question:** normal. Vane skips searching for general knowledge. Ask for current
  information, or say "search the web".
- **No sources at all:** public search engines block automated queries from time to time. Check
  `docker logs vane` and adjust `searxng\settings.yml`, then `docker compose restart`.

## Licence

[MIT](LICENSE) for the files in this repository. Vane, SearXNG and LM Studio have their own licences.
