# Tools to Run a Media Server on an External Drive

This repository contains simple tools to help you run a media server with its data and media library stored on an external drive.

> ⚠️ **Disclaimer:** This project is **not affiliated with or endorsed by any media server project mentioned here.** Use at your own discretion.

## ✅ Supported Media Servers

- [Jellyfin](https://github.com/jellyfin/jellyfin)

(Additional servers may be supported in the future.)

## 🚀 What This Does

Each script (e.g. `run_jellyfin_on_drive.sh`) is designed to:

1. Prompt you for the location of your media library (typically on an external drive).
2. Create a symlink at `/media-library` pointing to that location.
   This helps **decouple** the server’s configuration from the actual physical storage path.
3. Start the media server with its **data**, **config**, and **library** directories located on that external drive.
4. Optionally set the required permissions (e.g. Flatpak filesystem overrides) so that the server can access the external drive, if sandboxed.

## 📁 Why `/media-library`?

By using a consistent path like `/media-library`, you can:

- Move your data between systems or drives without reconfiguring the media server.
- Avoid hardcoding absolute paths into your server settings.
- Simplify backups and migrations.

## 🛠️ Scripts

| Script Name                | Description                        |
|---------------------------|------------------------------------|
| `run_jellyfin_on_drive.sh` | Sets up and runs Jellyfin with an external media library |

## 🧪 Requirements

- Bash
- `realpath`, `cut`, `grep`, `flatpak` (depending on use case)
- Appropriate permissions (e.g. `sudo` access for Flatpak overrides)

## 📄 License & Project Information

Distributed under the [BSD 3-Clause License](https://github.com/PhilippMeder/external-drive-media-server/blob/main/LICENSE).

Developed and maintained by [Philipp Meder](https://github.com/philippmeder).

* **Source code:** https://github.com/philippmeder/external-drive-media-server
* **Report bugs:** https://github.com/philippmeder/external-drive-media-server/issues