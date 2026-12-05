# Developer documentation

## Prepare the virtual machine

Use a dedicated Linux VM with a `beciftci` user and sudo access. Install Git, Make, OpenSSL, and curl. Install Docker Engine, Buildx, and the Compose plugin using the official instructions for [Debian](https://docs.docker.com/engine/install/debian/) or [Ubuntu](https://docs.docker.com/engine/install/ubuntu/).

Enable Docker at boot and give your VM account access to it. Sign out and back in after changing group membership.

```sh
sudo systemctl enable --now docker
sudo usermod -aG docker beciftci
docker compose version
```

Configure Docker's data directory before starting the project. Use `sudo install -d /etc/docker`, then `sudoedit /etc/docker/daemon.json`. Add this setting to the JSON object and preserve any existing keys.

```json
{
  "data-root": "/home/beciftci/data/docker"
}
```

Restart Docker and check the reported path. Docker keeps existing data at the old location when switching directories. If your VM already reports the expected path, skip this change.

```sh
sudo systemctl restart docker
docker info --format '{{.DockerRootDir}}'
```

In the VM, add this line to `/etc/hosts` using `sudoedit /etc/hosts`.

```text
127.0.0.1 beciftci.42.fr
```

## Build and operate

Keep your `.env` outside the repository. Transfer it to the VM before evaluation, for example to `~/InceptionAyar/.env`. Clone the submission repository, then copy the file into the clone from its root directory.

```sh
cp ~/InceptionAyar/.env srcs/.env
make
make ps
```

`make` requires a readable, nonempty `srcs/.env`. Edit the local file to change nonsecret settings before the first launch. `make setup` generates missing passwords and the local TLS certificate in `secrets/`. Both `make build` and `make` run this setup. Each `make` recreates the containers so MariaDB and WordPress apply current secret values, including when the files were regenerated. The default build uses the project Dockerfiles. Compose waits for service health.

Use `make logs` to inspect startup, `make restart` to restart services, and `make down` to stop them. Run Compose directly from the same directory when needed.

```sh
docker compose --env-file srcs/.env -f srcs/docker-compose.yml ps
docker network ls
docker volume inspect inception_db_data inception_wp_data
docker exec wordpress wp --allow-root user list
docker exec -it mariadb mariadb -u root -p
```

Use the local root password for MariaDB, then run `USE wordpress;` and `SHOW TABLES;`. The two named volumes are under `/home/beciftci/data/docker/volumes/`. One stores MariaDB data. The other stores WordPress files and is shared read-only with NGINX. Container removal and VM reboot preserve both volumes.

## Evaluation

Open the HTTPS site and confirm that HTTP on port 80 is closed. Check the certificate and TLS using the local certificate file.

```sh
curl --cacert secrets/tls.crt --tlsv1.2 --tls-max 1.2 https://beciftci.42.fr/
curl --cacert secrets/tls.crt --tlsv1.3 --tls-max 1.3 https://beciftci.42.fr/
```

Comment on a post as `reader`. Edit a page as `siteowner`. Reboot the VM, run `make`, and check that both changes are visible. Approve the comment in the dashboard if moderation is enabled.

For a PHP-FPM port change, update the listener in the WordPress Dockerfile, the WordPress health check in Compose, and `fastcgi_pass` in NGINX. For MariaDB, update `--port` in its startup script, `-P` in its Compose health check, and `db_port` in the WordPress startup script.

For an HTTPS port change to 8443, edit the NGINX mapping in Compose to `"8443:443"`. Rebuild the stack and update the site URLs in the existing WordPress installation.

```sh
make down
make
docker exec wordpress wp --allow-root option update home https://beciftci.42.fr:8443
docker exec wordpress wp --allow-root option update siteurl https://beciftci.42.fr:8443
```

For the internal port changes, run `make down` and `make`. Open the site and check the affected service. For HTTPS, use the new port in the URL. After the exercise, restore the original configuration and reset both URLs to `https://beciftci.42.fr` if you changed them.
