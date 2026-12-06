# User documentation

## Services

NGINX serves the site over HTTPS. WordPress manages pages, posts, and users. MariaDB stores site content and accounts.

## Start, stop, and check

Copy your local `.env` into the clone as `srcs/.env`. Run these commands from the repository root inside the VM.

| Command | Action |
| --- | --- |
| `make` | Build the images and start the site. |
| `make ps` | Check that all three containers are running and healthy. |
| `make logs` | Follow service logs. Press Ctrl+C to exit. |
| `make restart` | Restart the services. |
| `make down` | Stop the services and preserve both volumes. |

Open `https://beciftci.42.fr/` for the site and `https://beciftci.42.fr/wp-admin/` for administration. Use the VM browser and host mapping in [DEV_DOC.md](DEV_DOC.md). The local certificate is self-signed, so the browser may show a warning.

## Credentials

Each `make` creates any missing password files in `secrets/`. Generated passwords contain eight characters and include letters and digits. On startup, the stack applies these passwords to MariaDB and both WordPress accounts. Keep the files private and outside Git.

| Account | Password file |
| --- | --- |
| WordPress administrator `siteowner` | `wp_admin_password.txt` |
| WordPress subscriber `reader` | `wp_user_password.txt` |
| MariaDB application account `wp_app` | `db_password.txt` |
| MariaDB administrator `root` | `db_root_password.txt` |

To change an account password, update its local file in `secrets/` and run `make`. The files are authoritative, so a password changed only in WordPress will return to the file value on the next `make`. Back up the secret files if you want to retain the same passwords after deleting `secrets/`. If files are missing, `make` generates new passwords and applies them to the existing database.
