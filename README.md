# Vane (local Perplexity alternative)

Open: <http://localhost:3010> (this PC only). Model server: LM Studio on port 1234, which must be running.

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
| `docker-compose.yaml`, `.env` | Container, port, image tag, LM Studio address |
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
