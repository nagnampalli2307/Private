# Hetzner private application infrastructure with Load Balancer and Bastion NAT

This project extends the existing two-server deployment without changing the existing server names, locations, or private IPs. It adds one Hetzner LB11 Load Balancer and a dedicated subnet for its private interface.

## Architecture

- Location: `hel1` (Helsinki)
- Server image: Ubuntu 24.04
- Bastion: `cx23`, public IPv4 enabled, private IP `10.0.1.10`
- App: `cx23`, no public IPv4/IPv6, private IP `10.0.2.10`
- Load Balancer: `lb11`, public interface enabled, private IP `10.0.3.10`
- Private network: `10.0.0.0/16`
- Subnets: bastion `10.0.1.0/24`, app `10.0.2.0/24`, Load Balancer `10.0.3.0/24`
- Load Balancer service: HTTP `:80` to app server `:80`, private target
- Databases remain on the app server; their ports are not opened in the app firewall.
- Bastion provides outbound NAT for the app server using nftables.
- Terraform state remains in the existing Hetzner Object Storage bucket `infratfstate`.

## Important networking detail

The app server's outbound route is configured in Linux: first add a host route to the bastion through Hetzner's private gateway (`10.0.0.1`), then use the bastion (`10.0.1.10`) as the default gateway. The bastion forwards and masquerades traffic through its public interface.

The project deliberately does **not** create an `hcloud_network_route` for `0.0.0.0/0`. Hetzner Cloud Network routes are for destinations inside the private network range; a public default route is not the correct resource for this NAT design.

The app cloud-init route script uses a corrected interface match (`10[.]0[.]2[.]10`) and installs:

```bash
ip route replace 10.0.1.10/32 via 10.0.0.1 dev <private-interface>
ip route replace default via 10.0.1.10 dev <private-interface>
```

The bastion cloud-init enables IPv4 forwarding and nftables masquerading from `10.0.0.0/16` out through its public interface. The app cloud-init also configures persistent DNS servers through `systemd-resolved` (1.1.1.1 and 8.8.8.8), matching the DNS workaround used during initial setup.

## Load Balancer traffic and firewall

The Load Balancer is attached to subnet `10.0.3.0/24` with private IP `10.0.3.10`. Its target is the app server using the private network address. The app firewall allows TCP/80 only from `10.0.3.10/32`, and SSH only from the bastion `10.0.1.10/32`.

The Load Balancer listens on public TCP/80 and forwards HTTP to app TCP/80. Its HTTP health check requests `/` and expects HTTP 200, 301, or 302.

**Before the Load Balancer can report the app healthy**, a web server/container must be listening on app port 80. For Docker Compose, publish the web container on the app host interface, for example `80:80` (not `127.0.0.1:80:80`). The Hetzner app firewall limits access to the Load Balancer private IP. Do not publish MySQL (3306), MongoDB (27017), or PostgreSQL (5432) through the Load Balancer or open them in the public firewall.

## Prerequisites

- Terraform >= 1.10
- Hetzner Cloud API token with read/write access
- Existing Hetzner SSH key uploaded to the same project
- Existing Object Storage bucket `infratfstate` in `hel1`
- Object Storage access key and secret key
- Your current public IPv4 CIDR for bastion SSH ingress

## 1. Set credentials (macOS/Linux)

```bash
export HCLOUD_TOKEN="YOUR_HETZNER_CLOUD_API_TOKEN"
export TF_VAR_hcloud_token="$HCLOUD_TOKEN"
export AWS_ACCESS_KEY_ID="YOUR_OBJECT_STORAGE_ACCESS_KEY"
export AWS_SECRET_ACCESS_KEY="YOUR_OBJECT_STORAGE_SECRET_KEY"
```

## 2. Preserve and configure the existing backend

Copy the example only if you do not already have your configured `backend.hcl`:

```bash
cp -n backend.hcl.example backend.hcl
```

Keep the same bucket, key, region, endpoint, and credentials used by the currently deployed project. Do not change the state key and do not delete `.terraform` or the remote state.

## 3. Configure inputs

```bash
cp -n terraform.tfvars.example terraform.tfvars
```

Set `ssh_key_name` to the exact existing Hetzner SSH key name and `admin_cidr` to your current public IPv4 `/32`.

## 4. Initialize and review before applying

```bash
terraform init -backend-config=backend.hcl
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform show tfplan
```

**Review the plan carefully before applying.** It should add the `10.0.3.0/24` subnet, one LB11, its private-network attachment, target and HTTP service, and update the app firewall to allow TCP/80 from `10.0.3.10/32`. It should not destroy or replace the existing bastion or app server, private network, or existing subnets.

The server module ignores changes to `user_data` for already-managed servers to avoid replacing the manually configured servers. The corrected cloud-init templates are used if a server is newly created in the future. This means cloud-init template changes do not retroactively reconfigure the running servers.

If the plan proposes replacing either existing server or the private network, **do not apply**; share the plan first.

When the plan is correct:

```bash
terraform apply tfplan
```

## 5. Outputs and web access

```bash
terraform output
```

Use `load_balancer_public_ipv4` or `load_balancer_http_url` to test the public entry point:

```bash
curl -i "$(terraform output -raw load_balancer_http_url)"
```

The target will remain unhealthy until an HTTP service is listening on `10.0.2.10:80` and responds successfully to `/`.

## 6. SSH and database access

Bastion:

```bash
ssh root@BASTION_PUBLIC_IP
```

App through bastion:

```bash
ssh -J root@BASTION_PUBLIC_IP root@10.0.2.10
```

For MySQL from your Mac, open an SSH tunnel in one terminal:

```bash
ssh -N -L 3307:127.0.0.1:3306 -J root@BASTION_PUBLIC_IP root@10.0.2.10
```

Then connect your MySQL client to `127.0.0.1:3307`. Keep the tunnel terminal open while using the database.

## 7. HTTPS later

This deployment intentionally configures HTTP only. When you have a domain and are ready for TLS, add an HTTPS Load Balancer service on port 443 with a Hetzner-managed or uploaded certificate, and optionally redirect HTTP to HTTPS. Do not enable HTTPS without a domain/certificate plan.

## Security notes

- Bastion SSH ingress is restricted to `admin_cidr`.
- App SSH ingress is restricted to the bastion private IP.
- App HTTP ingress is restricted to the Load Balancer private IP.
- Databases are not exposed through the Load Balancer.
- Root SSH is key-only (`PermitRootLogin prohibit-password`, password authentication disabled) in the cloud-init templates.
- This is a learning/lab design. A production deployment should use non-root administration, managed/separate databases, backups, monitoring, and a deliberate TLS configuration.

## Destroy

```bash
terraform destroy
```

Destroy removes the resources managed by this Terraform configuration, including the Load Balancer, servers, firewalls and private network. It does not delete the pre-existing Object Storage bucket. Do not run destroy against the live environment unless you intend to remove it.


## 8. Persistent DNS and Mac SSH client configuration

The app cloud-init configures `systemd-resolved` with Cloudflare and Google DNS:
`1.1.1.1` and `8.8.8.8`, with `9.9.9.9` as fallback. It also ensures
`/etc/resolv.conf` points to the systemd-resolved stub file
`/run/systemd/resolve/stub-resolv.conf`. This keeps the resolver configuration
persistent across reboot instead of relying on a one-time manual edit.

On your Mac, copy the supplied `ssh_config.example` entries into `~/.ssh/config`.
Replace `BASTION_PUBLIC_IP` with the bastion's public IPv4 address and adjust
`IdentityFile` if your existing Hetzner SSH key uses a different local private-key
path. Then secure the config:

```bash
chmod 600 ~/.ssh/config
```

Connect using the aliases:

```bash
ssh hetzner-bastion
ssh hetzner-app
```

The `hetzner-app` alias uses `ProxyJump` through the bastion to reach the app's
private address `10.0.2.10`; the app server remains without a public IP.
For a MySQL tunnel from your Mac:

```bash
ssh -N -L 3307:127.0.0.1:3306 hetzner-app
```

Connect your local MySQL client to `127.0.0.1:3307` while the tunnel is running.
