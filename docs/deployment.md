# Deployment runbook

This runbook covers how production is set up, deployed, checked and rolled back.

- **Production** is one Oracle Cloud Always Free VM, which runs four containers under Docker Compose:
  - `caddy`: HTTPS on ports 80 and 443;
  - `app`: the Sewlect image from GHCR, pinned to a commit;
  - `postgres`: pgvector on Postgres 18, reachable only inside the stack;
  - `redis`.
- **Two one-off services** run only when asked: `seed` loads the catalog once (section 7), and `backup` uploads the nightly database dump to R2 (section 8).
- **The files** are in [`Backend/Sewlect/deploy`](../Backend/Sewlect/deploy):

| File | What it is |
|---|---|
| `compose.prod.yaml` | The production stack |
| `Caddyfile` | HTTPS, compression and the proxy to `app:8080` |
| `deploy.sh` | Deploys one commit, and rolls back if it fails |
| `backup.sh` | Dumps the database, checks the dump and uploads it to the backup bucket |
| `.env.prod.example` | Every value `.env.prod` needs |

### Moving off Aiven

Production used Aiven's free Postgres until the first live deploy. Building V16's HNSW index filled Aiven's free-plan disk and the service went read-only. The catalog needs roughly 1.5–2 GB once restored with its index, which no free managed Postgres offers. So:

- Postgres now runs on the VM, which is resized to 2 OCPU and 12 GB.
- Production starts fresh: the catalog is loaded from the `catalog-seed-v1` dump and users start empty.
- Aiven is no longer used. Nothing in the stack refers to it, and `aiven-ca.pem` can be deleted from the VM.

The production host is `sewlect.duckdns.org`. The commands below use `deploy` as the VM user and `~/sewlect` as the deploy folder; the workflow expects both.

## 1. The Oracle VM

### Create the instance

1. In the Oracle Cloud console, create an instance:

| Setting | Value |
|---|---|
| Image | Canonical Ubuntu 24.04 (the `aarch64` build) |
| Shape | `VM.Standard.A1.Flex`, 2 OCPU, 12 GB memory |
| Networking | A public subnet with a public IPv4 address |
| SSH key | Your own key, for the default `ubuntu` user |

   An existing 6 GB instance is resized from *Instance details → Edit → Edit shape*; the instance restarts, and the stack comes back on its own.
2. Point DuckDNS at the VM: on duckdns.org, set `sewlect` to the instance's public IP. The IP stays the same while the instance exists, including across stops and reboots.

### Open the ports

Ports must be open in two places: the subnet's security list and the VM's own firewall.

1. **Security list.** In the subnet's security list, add stateful ingress rules from `0.0.0.0/0`:
   - TCP 22, which is already there;
   - TCP 80;
   - TCP 443.

   Leave UDP 443 closed: Caddy serves HTTP/1.1 and HTTP/2 only.
2. **The VM's iptables.** Oracle's Ubuntu image rejects everything except SSH in its own iptables. Find the line number of the `REJECT` rule:
   ```bash
   sudo iptables -L INPUT --line-numbers
   ```
3. Insert both rules above it. Replace `<n>` with that line number:
   ```bash
   sudo iptables -I INPUT <n> -m state --state NEW -p tcp --dport 443 -j ACCEPT
   sudo iptables -I INPUT <n> -m state --state NEW -p tcp --dport 80 -j ACCEPT
   sudo netfilter-persistent save
   ```

## 2. Docker

Install Docker Engine and the Compose plugin from Docker's apt repository. Ubuntu's own `docker.io` package has no Compose v2.

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
docker compose version
```

The Docker service starts at boot. Every container has `restart: unless-stopped`, so the stack comes back after a reboot.

## 3. The `deploy` user

GitHub Actions signs in as `deploy`. Membership of the `docker` group is equivalent to root, so its key is a production secret.

1. On your machine, create a key pair for Actions:
   ```bash
   ssh-keygen -t ed25519 -f sewlect-deploy -C github-actions-deploy -N ""
   ```
2. On the VM, create the user and authorise the key. Paste the contents of `sewlect-deploy.pub` where it says to:
   ```bash
   sudo adduser --disabled-password --gecos "" deploy
   sudo usermod -aG docker deploy
   sudo install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
   echo "<contents of sewlect-deploy.pub>" | sudo tee /home/deploy/.ssh/authorized_keys > /dev/null
   sudo chown deploy:deploy /home/deploy/.ssh/authorized_keys
   sudo chmod 600 /home/deploy/.ssh/authorized_keys
   ```
3. From your machine, check the login: `ssh -i sewlect-deploy deploy@sewlect.duckdns.org docker ps` should list no containers, with no error.

## 4. The deploy folder and `.env.prod`

The commands in this section run as `deploy`: use `sudo -iu deploy`.

1. Create the folder:
   ```bash
   mkdir -p ~/sewlect && cd ~/sewlect
   ```
2. **`.env.prod`.** It holds exactly the keys in `.env.prod.example`. If you created it for Aiven, compare the two key lists: remove `DB_HOST` and `DB_PORT`, and add the `BACKUP_R2_*` keys.
   - **Database:** `DB_NAME=sewlect` and `DB_USER=sewlect`. The Postgres container creates both on its first start.
   - **Copied values:** `R2_*`, `DEEPINFRA_API_KEY` and `FASHN_API_KEY` from the existing accounts. `R2_S3_API` is the account endpoint alone, `https://<account id>.r2.cloudflarestorage.com`, with no `/<bucket>` path: the app and `backup.sh` add the bucket themselves. A trailing `/sewlect` sends backups to the image bucket, where they fail with `AccessDenied`, and puts the app's objects under a `sewlect/` prefix.
   - **New production secrets.** Generate these on the VM:
     ```bash
     openssl rand -base64 48   # JWT_SECRET
     openssl rand -base64 48   # RATE_LIMIT_HASH_SECRET
     openssl rand -hex 32      # REDIS_PASSWORD
     openssl rand -hex 32      # DB_PASSWORD
     ```
     Set `DB_PASSWORD` before the first start. Postgres stores it in the `postgres-data` volume when it creates the database, so changing it in `.env.prod` later doesn't change it in Postgres.
   - **Backups:** the `BACKUP_R2_*` keys, from section 8. Deploys work while they are empty; only `backup.sh` needs them.
   - **Catalog audit and wear profile:** no extra key. The judge (`nace-ai/drex-max-v2`) runs on DeepInfra with `DEEPINFRA_API_KEY`. `AI_CLASSIFIER_MODELS` and `AI_CLASSIFIER_MODEL` are optional; if they are set, they must read `nace-ai/drex-max-v2` (DeepInfra retired `nace-ai/drex-max` on 2026-12-19). `CATALOG_WEAR_PROFILE_CONCURRENCY` and `CATALOG_WEAR_PROFILE_CHUNK_SIZE` (default 4 and 40) tune the wear-profile job. `DEEPINFRA_DECISIONS_URL` is optional and defaults to the public endpoint. Set a spending limit in DeepInfra's billing settings: when it is reached, audit and embedding jobs stop with DeepInfra's reason and can be resumed. The same applies to the wear-profile job.
   - **Permissions:**
     ```bash
     chmod 600 .env.prod
     ```
3. **GHCR.** The image package `ghcr.io/iamblue07/sewlect` must be public, so the VM can pull it without signing in: on GitHub, open *Packages → sewlect → Package settings → Change visibility → Public*.

The deploy workflow copies `compose.prod.yaml`, `Caddyfile`, `deploy.sh` and `backup.sh` into this folder on every deploy. Only `.env.prod`, `.deployed-tag`, `seed/`, `backups/` and `backup.log` live there permanently, and none of them is in git. The database itself lives in the `postgres-data` Docker volume.

## 5. GitHub

1. **Create the environment.** Go to *Settings → Environments → New environment* and name it `production`.
   - Under *Deployment branches and tags*, choose *Selected branches and tags* and add `master`.
2. **Add the environment's secrets:**

| Secret | Value |
|---|---|
| `DEPLOY_HOST` | `sewlect.duckdns.org` |
| `DEPLOY_USER` | `deploy` |
| `DEPLOY_SSH_KEY` | The whole contents of the private key `sewlect-deploy`, including the `BEGIN` and `END` lines |
| `DEPLOY_KNOWN_HOSTS` | The output of `ssh-keyscan -t ed25519 sewlect.duckdns.org` |

   Before you save `DEPLOY_KNOWN_HOSTS`, check that the key you scanned is the VM's own. Compare the fingerprint of the scanned line with `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` on the VM. The workflow always checks host keys, so a wrong or missing line fails the deploy instead of trusting the server.
3. **Turn deploys on.** Under *Settings → Secrets and variables → Actions → Variables*, add the repository variable `DEPLOY_ENABLED` with the value `true`. While it is missing or has any other value, CI skips the `deploy` job, and `master` stays green.

## 6. Deploys and rollbacks

### How a deploy runs

A push to `master` runs CI:

1. **`verify`** runs the backend tests. **`deploy-files`** runs `shellcheck` and `docker compose config` on the deploy files.
2. **`image`** builds and pushes `ghcr.io/iamblue07/sewlect:<commit sha>`.
3. **`deploy`** runs the *Deploy* workflow with that sha, if `DEPLOY_ENABLED` is `true`. *Deploy*:
   1. checks that the tag is a 40-character commit sha;
   2. checks out that commit, so the deploy files match the image;
   3. copies the files to `~/sewlect` over SSH;
   4. runs `./deploy.sh <sha>` on the VM.
4. **`deploy.sh`** pulls the image and runs `docker compose up -d --wait`. It waits up to 5 minutes for the app's healthcheck.
   - **If the app becomes healthy,** it records the sha in `.deployed-tag` and prunes dangling images.
   - **If it doesn't,** it prints the last 100 lines of the app's log, brings the previously deployed sha back up, and fails the job. The Actions log shows the app log and whether the rollback worked.

Only one deploy runs at a time: deploys queue in the `production` concurrency group and are never cancelled half-way.

### Roll back or redeploy

1. Go to *Actions → Deploy → Run workflow*.
2. Enter the full sha of the commit you want. Its image must exist, which is true of every commit that passed CI on `master`.

You can also run it on the VM, as `deploy`:

```bash
cd ~/sewlect && ./deploy.sh <sha>
```

**Rolling back past a migration.** Flyway ignores migrations it doesn't know, so an older image starts against a newer schema. That only works if the newer migrations were additive. If a migration renamed or dropped a column that the older code uses, the older app fails its healthcheck, and `deploy.sh` restores the newer version.

Rollbacks never touch the database. To go back to earlier data, restore a backup (section 8).

## 7. First load of the catalog

The first deploy starts with an empty database: Flyway creates the schema, and users start empty. The catalog comes from the `catalog-seed-v1` dump. Load it once, after the first deploy is healthy, as `deploy`:

1. Download the release asset `catalog.dump` from the `catalog-seed-v1` release on GitHub into `~/sewlect/seed/`:
   ```bash
   mkdir -p ~/sewlect/seed
   curl -fL -o ~/sewlect/seed/catalog.dump \
     https://github.com/iamblue07/Sewlect/releases/download/catalog-seed-v1/catalog.dump
   ```
2. Run the seed:
   ```bash
   cd ~/sewlect
   SEWLECT_IMAGE_TAG="$(cat .deployed-tag)" docker compose -f compose.prod.yaml --env-file .env.prod --profile seed run --rm seed
   ```

What it does:
- It skips if there's no `seed/catalog.dump`.
- If `products` already has rows, it skips the restore and only makes sure the HNSW index exists.
- Otherwise it drops the HNSW index, restores `style_tags`, `products`, `product_variants` and `product_style_tags`, rebuilds the index with V16's definition, and runs `ANALYZE`. Building the index once after the load is much faster than updating it for every inserted row.

The restore and the index build run in **one transaction**. If anything fails, nothing is kept, the index from V16 is still there, and running the seed again starts over. It is always safe to run again.

Expect a long run: the index build over 44k vectors takes most of it. Keep the SSH session open until it prints `Catalog seed complete`, or run it inside `tmux`. Afterwards the dump can be deleted to save disk.

Products added or described after the dump have no embedding. Fill them from the app's admin console with the **Embed missing** job (or `POST /api/v1/admin/jobs {"type":"EMBED_MISSING"}`), which runs on DeepInfra; production has no Ollama.

## 8. Backups

`backup.sh` dumps the database with `pg_dump -Fc`, checks the dump with `pg_restore --list`, and uploads it to a private R2 bucket. It then deletes backups older than 7 days from the bucket. A dump that is empty, unreadable or has no `products` data is never uploaded. The local copy is always deleted.

The `backup` service runs `rclone` with only the backup token. It never sees the app's secrets.

### Set up the bucket

1. In Cloudflare, under *R2 → Create bucket*, create a bucket such as `sewlect-backups`. It must be **private** (no public access, no custom domain), and it must not be the image bucket `R2_BUCKET`.
2. Under *R2 → Manage API tokens → Create API token*, create a token with *Object Read & Write*, applied **only to the backup bucket**.
3. In `.env.prod`, set `BACKUP_R2_BUCKET`, `BACKUP_R2_ACCESS_KEY_ID` and `BACKUP_R2_SECRET_ACCESS_KEY`. The endpoint is the existing `R2_S3_API`.

### Run it every night

As `deploy`, run `crontab -e` and add:

```cron
15 3 * * * $HOME/sewlect/backup.sh >> $HOME/sewlect/backup.log 2>&1
```

The VM's clock is UTC, so this runs at 03:15 UTC. Each run ends with one line such as `Uploaded sewlect-20261207T031500Z.dump (412M) to sewlect-backups`. A failure prints why and exits non-zero.

### Run it by hand

```bash
~/sewlect/backup.sh
```

The bucket should then show the new `sewlect-<UTC time>.dump`.

### Restore a dump

Restoring replaces every table with the dump's contents. As `deploy`, with the `dc` helper from section 10:

1. List the backups and download one into `~/sewlect/backups/`:
   ```bash
   dc --profile backup run --rm backup lsl r2:<bucket>
   dc --profile backup run --rm --user "$(id -u):$(id -g)" backup copyto r2:<bucket>/<name>.dump /backups/<name>.dump
   ```
2. Stop the app, so nothing writes during the restore:
   ```bash
   dc stop app
   ```
3. Restore into the postgres container:
   ```bash
   dc exec -T postgres sh -c 'pg_restore --clean --if-exists --no-owner -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < backups/<name>.dump
   ```
4. Start the app and delete the local copy:
   ```bash
   dc up -d --wait
   rm backups/<name>.dump
   ```

## 9. Checks after a deploy

1. **Health:**
   ```bash
   curl -fsS https://sewlect.duckdns.org/actuator/health
   ```
   The response should be `{"status":"UP"}`, or a JSON body containing `"UP"`.
2. **HTTP redirects to HTTPS:**
   ```bash
   curl -sI http://sewlect.duckdns.org/actuator/health
   ```
   The response should be `308`, with `Location: https://…`.
3. **The deployed commit,** on the VM:
   ```bash
   cat ~/sewlect/.deployed-tag
   ```
   It should be the sha shown in the Actions run.
4. **Android App Links.** Run these once the release fingerprint is set:
   ```bash
   curl -fsS https://sewlect.duckdns.org/.well-known/assetlinks.json
   adb shell pm get-app-links com.sewlect.app
   ```
   `assetlinks.json` should return the release fingerprint. `pm get-app-links` should show `sewlect.duckdns.org: verified`.

**Setting the fingerprint.** `SHARE_ANDROID_SHA256_FINGERPRINTS` is the upload key's SHA-256 fingerprint.

1. Read it with:
   ```bash
   keytool -list -v -keystore upload-keystore.jks -alias upload
   ```
   It is the `SHA256:` line.
2. Put it in `.env.prod`.
3. Restart the app with the new value:
   ```bash
   ./deploy.sh "$(cat .deployed-tag)"
   ```

## 10. Troubleshooting

Every Compose command needs the image tag. On the VM, as `deploy`, define this helper first:

```bash
cd ~/sewlect
dc() { SEWLECT_IMAGE_TAG="$(cat .deployed-tag)" docker compose -f compose.prod.yaml --env-file .env.prod "$@"; }
```

### Containers and logs

```bash
dc ps
dc logs --tail 200 app
dc logs --tail 100 redis
```

- **The app restarts in a loop:** look for the first exception in `dc logs app`.
- **Logs and disk:** logs rotate at 10 MB × 5 files per container. Deploys prune only dangling images, so older commit images build up. Remove them now and then with `docker image prune -a`; a rollback simply pulls its image again.

### HTTPS certificate

```bash
dc logs caddy | grep -iE "certificate|acme|error"
```

Caddy gets and renews the Let's Encrypt certificate itself. If it fails, check that:
- DuckDNS points at the VM's current public IP;
- ports 80 and 443 are open in both the security list and iptables (section 1).

The certificates live in the `caddy-data` volume. Never delete it: getting new certificates over and over runs into Let's Encrypt's rate limits.

### Oracle idle reclamation

Oracle can stop Always Free instances that stay idle for 7 days. For A1 shapes, idle means CPU, network and memory all stay low.

- **If the instance was stopped,** start it from the console. Docker and every container start again on their own.
- **To prevent it,** upgrade the tenancy to Pay As You Go. Always Free resources stay free, and the instance is no longer reclaimed.

### Postgres

```bash
dc logs --tail 200 postgres
dc exec postgres sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
```

Postgres has no published port. Admin access is `psql` inside the container, over SSH, as above.

- **The app can't connect:** check that `dc ps` shows `postgres` as healthy, then look at its log.
- **Password authentication fails** after `DB_PASSWORD` changed: Postgres keeps the password it was created with. Set it back in `.env.prod`, or change it in Postgres with `ALTER USER sewlect PASSWORD '…'` and redeploy.
- **Out of memory:** Postgres is limited to 3 GB, and `dc ps` or `docker inspect` shows `OOMKilled` after a kill.

### Disk space

```bash
df -h /
docker system df
```

The database, old commit images and logs are the big users. To free space:
- remove old images with `docker image prune -a`;
- delete `seed/catalog.dump` once the catalog is loaded;
- check that `backups/` is empty, since `backup.sh` deletes its local copy.
