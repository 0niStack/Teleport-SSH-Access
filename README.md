# teleport-ssh

Teleport access plane: **VM1** runs auth + proxy, **VM2** joins as an SSH node.
You connect from your laptop with `tsh` or the web UI and get session recording.

```
laptop (tsh / browser) --443--> VM1 (auth + proxy) <--443 outbound-- VM2 (node)
```

## Layout

```
.env.example        settings (copy to .env)
Makefile
01-proxy/           VM1: install, create-user, token
02-node/            VM2: join
03-client/          laptop: login
```

## Prerequisites

- Ubuntu on both VMs, sudo access
- DNS name pointing at VM1 (e.g. `tele.example.com`)
- VM1 allows inbound 443; VM2 only needs outbound 443 to VM1
- No domain? See "Lab mode" below

## Run

Copy this folder to each machine and run `cp .env.example .env`, then edit it.

### 1. VM1

```bash
make install-proxy
make create-user      # open the printed invite link, set password + 2FA
make token            # copy the token
```

### 2. VM2

Put the token in `.env` as `JOIN_TOKEN`, then:

```bash
make install-node
```

### 3. Laptop

Install `tsh` (https://goteleport.com/docs/installation/), copy `.env`, then:

```bash
make login            # lists nodes, VM2 should appear
make ssh HOST=<vm2-hostname>
```

Or open `https://<PROXY_HOST>` and click Connect on the node.

## Lab mode (no domain)

Leave `ACME_EMAIL` empty and set `PROXY_IP` to VM1's public IP. Teleport uses a
self-signed cert. After `make token`, put the printed CA pin into `CA_PIN` on VM2.
`make login` adds `--insecure` automatically.

## Notes

- Session recordings live on VM1 in `/var/lib/teleport`, replay them in the web UI.
- Once it works, restrict port 22 on VM2 to localhost or your admin IP.
- More nodes: `make token` on VM1, then `make install-node` on each new VM.
- Tokens expire after 1h. Generate a new one if the join fails.
- Add `ACME_EMAIL` and the `PROXY_HOST` DNS record before switching from lab to production mode; reinstall the config on both VMs.
