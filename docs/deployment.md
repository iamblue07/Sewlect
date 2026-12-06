# Deployment runbook

This runbook covers how production is set up, deployed, checked and rolled back.

- **Production** is one Oracle Cloud Always Free VM, which runs three containers under Docker Compose:
  - `caddy`: HTTPS on ports 80 and 443;
  - `app`: the Sewlect image from GHCR, pinned to a commit;
  - `redis`.
- **Postgres** is the Aiven service.
- **The files** are in [`Backend/Sewlect/deploy`](../Backend/Sewlect/deploy):

| File | What it is |
|---|---|
| `compose.prod.yaml` | The production stack |
| `Caddyfile` | HTTPS, compression and the proxy to `app:8080` |
| `deploy.sh` | Deploys one commit, and rolls back if it fails |
| `.env.prod.example` | Every value `.env.prod` needs |

The production host is `sewlect.duckdns.org`. The commands below use `deploy` as the VM user and `~/sewlect` as the deploy folder; the workflow expects both.

## 1. The Oracle VM

### Create the instance

1. In the Oracle Cloud console, create an instance:

| Setting | Value |
|---|---|
| Image | Canonical Ubuntu 24.04 (the `aarch64` build) |
| Shape | `VM.Standard.A1.Flex`, 2 OCPU, 6 GB memory |
| Networking | A public subnet with a public IPv4 address |
| SSH key | Your own key, for the default `ubuntu` user |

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

## 4. The deploy folder, `.env.prod` and `aiven-ca.pem`

The commands in this section run as `deploy`: use `sudo -iu deploy`.

1. Create the folder:
   ```bash
   mkdir -p ~/sewlect && cd ~/sewlect
   ```
2. **`.env.prod`.** It holds exactly the keys in `.env.prod.example`. If you created it before this runbook, compare the two key lists; nothing else is needed.
   - **Copied values:**
     - `DB_*` from the Aiven service's overview;
     - `R2_*`, `DEEPINFRA_API_KEY` and `FASHN_API_KEY` from the existing accounts.
   - **New production secrets.** Generate these on the VM:
     ```bash
     openssl rand -base64 48   # JWT_SECRET
     openssl rand -base64 48   # RATE_LIMIT_HASH_SECRET
     openssl rand -hex 32      # REDIS_PASSWORD
     ```
   - **Permissions:**
     ```bash
     chmod 600 .env.prod
     ```
3. **`aiven-ca.pem`.** Download the CA certificate from the Aiven service's overview and save it as `~/sewlect/aiven-ca.pem`. It is public, not a secret. Give it mode `644`: the app runs as an unprivileged user inside the container and must be able to read it:
   ```bash
   chmod 644 aiven-ca.pem
   ```
4. **Aiven's IP allow-list.** In Aiven, under *Allowed IP addresses*, add the VM's public IP as `<ip>/32`, unless the service already allows every address.
5. **GHCR.** The image package `ghcr.io/iamblue07/sewlect` must be public, so the VM can pull it without signing in: on GitHub, open *Packages → sewlect → Package settings → Change visibility → Public*.

The deploy workflow copies `compose.prod.yaml`, `Caddyfile` and `deploy.sh` into this folder on every deploy. Only `.env.prod`, `aiven-ca.pem` and `.deployed-tag` live there permanently, and none of them is in git.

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

## 7. Checks after a deploy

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

## 8. Troubleshooting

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

### Database connection

If the app log shows connection timeouts or refusals to the database:
1. Check that the VM's public IP is on Aiven's allow-list.
2. Check that the Aiven service is running.

If it shows a TLS or certificate error instead, check that `aiven-ca.pem` is the service's current CA certificate and has mode `644`.
