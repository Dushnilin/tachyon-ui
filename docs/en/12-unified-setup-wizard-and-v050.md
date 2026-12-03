# 12. Unified Setup Wizard & `v0.5.0-rc.3` Capabilities

[Русская версия](../ru/12-unified-setup-wizard-and-v050.md) | [Complete Guide](00-complete-guide.md) | [Full Cluster Setup Guide](07-full-setup-and-cluster-guide.md) | [Complete UI Reference](11-ui-every-tab-and-button-guide.md) | [Back to Index](../../README.md)

Starting with **`tachyon-ui v0.5.0`** (current release candidate **`v0.5.0-rc.3`** + **`tachyon-core 0.7.0-rc.5`**), full infrastructure provisioning is consolidated into the **Unified Setup Wizard** (`#modal-unified-setup-wizard`), alongside enterprise security, billing, analytics modules, the upgraded subscription balancer drawer, and native **Telegram MTProxy (Fake-TLS)**.

---

## 1. Unified Setup Wizard (`modal-unified-setup-wizard`)

| Step 0: Mode (`Standalone` / `Master + Fleet` / `Child`) | Step 1: Nodes Fleet (`Bulk Paste`) & Stealth Site |
| :---: | :---: |
| ![Unified Setup Wizard — Step 0](../images/ui/en/ui-18-unified-wizard-step0.png) | ![Unified Setup Wizard — Step 1](../images/ui/en/ui-19-unified-wizard-step1.png) |

| Step 2: Protocols, Site Checks & 1-Click WARP | Step 3: Balancers & Service Routing Rules |
| :---: | :---: |
| ![Unified Setup Wizard — Step 2](../images/ui/en/ui-20-unified-wizard-step2.png) | ![Unified Setup Wizard — Step 3](../images/ui/en/ui-21-unified-wizard-step3.png) |

| Step 4: Subscription, Squad & Auto-Sync | Step 5: Dry-Run Preview & Rollout |
| :---: | :---: |
| ![Unified Setup Wizard — Step 4](../images/ui/en/ui-22-unified-wizard-step4.png) | ![Unified Setup Wizard — Step 5 (Dry-Run)](../images/ui/en/ui-23-unified-wizard-step5.png) |

### Entry Points in the UI

- **Dashboard (`#dashboard`)**: **Unified Setup Wizard** button.
- **Command Palette (`Ctrl+K`)**: quick launch action for the Unified Setup Wizard.
- **Nodes (`#nodes`)** and **Settings (`#settings`)**: direct scenario launch buttons.
- **Cluster Wizard (`#modal-cluster-wizard`, Step 1)**: quick link into multi-node fleet onboarding (`1..50` nodes).

### All Three Panel Modes

| Mode | Use Case | What the Wizard Configures |
| :--- | :--- | :--- |
| **`standalone`** | Turnkey single server | Country, `public_host`, Dual-Stack IPv6 (`::`), optional admin credential setup/update, domain/SSL/stealth cover site, selected inbound protocols, optional 1-Click WARP + AI routes, dynamic balancers, subscription, and optional Squad. |
| **`master`** | Primary panel + Child fleet (`1..50`) | Promotes the current panel to `master` (optional `master_child_only` with no local proxies), configures local domain/stealth site, provisions fresh VPS nodes via SSH and/or connects existing `Child` panels (`1..50` mixed fleet), deploys protocols and WARP, builds a unified subscription + Squad + dynamic balancers, and syncs clients across the fleet. |
| **`child`** | Cluster worker node | Switches the panel to `child` mode, sets `public_host` & IPv6, generates/rotates the **Cluster API Token**, optionally sets/rotates admin credentials, configures domain/stealth site & starter protocols, and outputs a ready-to-paste **Master Bulk Import** line. |

### The 6 Wizard Steps

| Step | Stage | Key Options |
| :---: | :--- | :--- |
| **0** | **Operating Mode** | Choose `Standalone`, `Master + Child Fleet (1..50)`, or `Child`. |
| **1** | **Nodes & Stealth Site** | **Local Panel:** country, `public_host`, Dual-Stack IPv6 (`::`), admin username/password setup, Cluster API Token rotation (in `child` mode).<br>**Domain, SSL & Stealth Site (`SiteDomainSetupSpec`):** domain name, profile (`unified_443_native`, `reality_self_steal_443`, `dedicated_https`, `nginx_stream_split`), site template (`cloud_docs`, etc.), title, `decoy_upstream`, `web_base_path`, `sub_path`, ACME certificate issuance, `covert_knock_enabled`, `hsts_enabled`, and automatic domain profile propagation to fleet nodes with domains.<br>**Fleet Nodes (`master` mode):** shared SSH defaults (`ssh_port`, `ssh_user`, password/private key, `panel_port`, `push_local_binary`), child admin password mode (`random` per node or shared), adding mixed `ssh` + `existing_panel` nodes, and multi-line **Bulk Paste**. |
| **2** | **Protocols & 1-Click WARP** | 1-click presets (*Anti-DPI Standard*, *Stealth Site + Unified 443*, *Router / OpenWrt Pro*, *Max Compatibility*), full protocol matrix (`vless_reality`, `vless_xhttp_reality`, `tewfai_multi`, `tewfai`, `hysteria2`, `hysteria2_salamander`, `tuic`, `anytls`, `naive_https`, `amneziawg`, `wireguard`), custom ports/SNI/`awg_port_hopping`, **1-Click Cloudflare WARP** + server-side **AI → WARP** routing, plus collapsible **per-node overrides** (`protocols_override` & `enable_warp`). |
| **3** | **Balancers & Service Routing** | Primary `auto` (`least_test`, `stability`, `hedged`, `failover`, `interval_secs`, `tolerance_ms`), manual `proxy` selector, **per-country** (`country-<cc>`), **per-protocol** (`proto-reality`, `proto-tewfai`, `proto-quic`, `proto-awg`), and **per-service** rules (`ai`, `youtube`, `streaming`, `social`, `gaming`, `dev`, `telegram`, `ru_direct`, or custom domains/ports) with target (`countries` / `warp` / `direct` / `auto`) and enforcement (`client_only` / `both` / `server_warp`). |
| **4** | **Subscription & Squad** | Create new (`create_new`), attach/update existing (`attach_existing`), or skip (`none`); set `sub_id`, `remark`, device/traffic/expiry limits, `start_on_first_use`, `strict_routing_only`, `auto_filter_client_protocols`, `sub_client_telegram_ws`, balancer merge mode (`merge`/`replace`), **Squad (`AccessGroupRecord`)** creation, and immediate cluster client sync. |
| **5** | **Dry-Run, Rollout & Vault** | Runs **Dry-Run Preview** first (validation errors, per-protocol domain/site requirement warnings, planned nodes/balancers/rules). During execution shows per-node live logs/progress, cancel button, and inline **`retry-failed`** with per-node credential/URL overrides. |

### Bulk Paste Formats (Step 1)

One server per line (blank lines and `#` comments are ignored):

```text
# Clean VPS via SSH: <host[:ssh_port]> [CC] [Name] [ssh_user] [ssh_password]
198.51.100.10 DE DE-Frankfurt-1 root S3cretPass!
[2001:db8::25]:2222 NL NL-Amsterdam-1

# Existing Child Panel: <url> <cluster_api_token> [CC] [Name]
https://fi1.example.com:2053 tok_abc123def456 FI FI-Helsinki-1
```

### Protocol Domain & Stealth Site Requirements (`ProtocolRequirementInfo`)

The wizard checks selected presets continuously and during Dry-Run:

| Preset | Domain & Site Requirement | Behavior |
| :--- | :--- | :--- |
| **`vless_reality`**, **`vless_xhttp_reality`** | Not required (works by IP) | Uses external SNI (`www.microsoft.com` default); shares `:443` cleanly under `Unified 443 Front`. |
| **`amneziawg`**, **`wireguard`** | Not required (L3 UDP by IP) | `amneziawg` auto-generates randomized `H1..H4`, `MTU 1280`, and optional Port Hopping. |
| **`tewfai_multi`**, **`tewfai`**, **`hysteria2`**, **`hysteria2_salamander`**, **`tuic`**, **`anytls`** | Domain + Site recommended | Uses trusted ACME/TLS (and `Unified 443 Front` for TCP/XHTTP/AnyTLS) when a domain is configured; falls back to self-signed TLS by IP. |
| **`naive_https`** | **Domain + Stealth Site required** | Mimics standard HTTPS browser traffic over `:443` with a real domain and cover site. If missing, Dry-Run blocks launch and offers a 1-click jump back to Step 1. |

### Final Summary & Credentials Vault

Once deployment finishes, Step 5 displays the **Deployment Summary & Credentials Vault (`SetupSummaryReport`)**:
- **Local Panel Card:** Sign-in URL (including `web_base_path`), decoy URL (`decoy_url`), admin username, generated/configured password (masked with 👁 reveal and 📋 copy), Cluster API Token, raised protocols/ports, and for `child` mode a 1-click **Master Bulk Import** string.
- **Fleet Nodes Table:** Per-node status (`done` / `failed`), panel URL, domain/site mode, admin login, generated/shared password, Cluster API Token, active protocols/ports, and WARP status.
- **Subscription & Squad Card:** Final subscription URL, scannable **QR code**, generated balancers, service rules, and linked Squad.
- **RAM-Only Security & Exports:** Download the full report as **`.TXT`** or **`.JSON`**, or wipe all credentials immediately with **Clear Secrets from RAM**. Generated/child passwords and tokens are **never written to disk in plaintext** by the wizard and auto-expire from RAM after **30 minutes**.

### Setup Wizard REST API (Blocked for `ReadOnly` API Keys)

| Method & Endpoint | Purpose |
| :--- | :--- |
| `POST /api/setup-wizard/preview` | Dry-Run validation: protocol site/domain requirement checks, node parsing, and planned balancers/rules preview. |
| `POST /api/setup-wizard/start` | Starts asynchronous deployment (`Semaphore(3)` parallel rollout for up to 50 nodes). |
| `GET /api/setup-wizard/status` | Returns job progress, per-node logs, and `SetupSummaryReport` while secrets TTL is active. |
| `POST /api/setup-wizard/cancel` | Requests cancellation of the active deployment job. |
| `POST /api/setup-wizard/retry-failed` | Retries only `failed` nodes with optional per-node `overrides` (updated SSH host/password or panel URL/token). |
| `POST /api/setup-wizard/clear-secrets` | Immediately wipes plaintext passwords and tokens from `SetupSummaryReport` in server RAM. |

---

## 2. Dynamic Balancer Selectors & Service Rules

Subscriptions across both JSON profiles (`tachyon` / `sing-box` / `openwrt`) and Clash/Mihomo YAML support dynamic member selectors inside `SubBalancerRecord`:

| Selector | Resolved Outbound Members |
| :--- | :--- |
| **`@all`** | All active leaf proxy outbounds (`valid_leaf_tags`) in the subscription (excluding synthetic/info nodes). |
| **`@country:<CC>`** | All active leaf outbounds matching 2-letter ISO country `<CC>` (e.g., `@country:DE`, `@country:NL`). |
| **`@proto:<family>`** | Matches protocol family: `reality`, `tewfai`, `quic` (`hysteria2`/`tuic`), `awg` (`amneziawg`/`wireguard`), `naive`, `anytls`, etc. |
| **`@node:<id>`** | All active leaf outbounds belonging to a specific node (`local` or managed Child node ID). |

- Empty dynamic groups automatically filter cleanly or fall back without emitting invalid/dangling outbound references.
- Subscription routing rules (`SubNodeRuleRecord`) explicitly support `direct`, `block`, and any synthesized balancer tag (`auto`, `proxy`, `country-*`, `proto-*`, `svc-*`).

---

## 3. Security: TOTP 2FA, Admin IP Allowlist & Alerts

![Security: TOTP 2FA & Admin IP Allowlist](../images/ui/en/ui-27-security-2fa-allowlist-backups.png)

- **RFC 6238 TOTP 2FA:** Base32/SHA-1 authenticator app enrollment via QR code in panel settings.
- **8 Single-Use Recovery Codes (`XXXX-XXXX`):** Generated on activation for emergency fallback logins.
- **Admin IP/CIDR Allowlist (`admin_ip_allowlist`):** Restricts admin UI and privileged API access to approved IPv4/IPv6 addresses/CIDR ranges, paired with Telegram/Webhook alerts on new-IP admin logins.
- **CLI Recovery (`tachyon-panel ctl`):**
  ```bash
  tachyon-ui ctl reset-2fa [--user admin] [--clear-ip-allowlist]
  ```

---

## 4. Cloud Backups: S3 / Cloudflare R2 & WebDAV

- **Zero External Dependencies:** Built-in pure-Rust **AWS SigV4** client for Amazon S3, Cloudflare R2, MinIO, Wasabi, and S3-compatible object stores, plus **WebDAV** support (Nextcloud, ownCloud, etc.).
- **Encryption & Retention:** Optional `.tybk` backup encryption, automatic retention pruning (`keep_remote_last`), scheduled periodic uploads (`interval_hours`), connection testing (`POST /api/cloud-backup/test`), and manual upload (`POST /api/cloud-backup/upload`).

---

## 5. Squads (`AccessGroupRecord`) & Subscription Response Rules

| Dynamic Access Groups (`Squads`) | Subscription Response Rules (`SRR`) |
| :---: | :---: |
| ![Squads Modal](../images/ui/en/ui-24-squads-modal.png) | ![Subscription Response Rules Modal](../images/ui/en/ui-25-srr-rules-modal.png) |

- **Squads:** Group access profiles binding users to specific local inbounds and managed Child nodes, with priorities, group bandwidth limits (`speed_limit_mbps`), and idempotent cluster-wide client sync.
- **Subscription Response Rules (`SRR`):** Conditional subscription shaping based on client OS, `User-Agent`, allowed countries (`only_countries`), and excluded protocols/transports.
- **Client Auto-Filtering & Quota Info Nodes:** `auto_filter_client_protocols` adapts exported nodes per client capability, while optional traffic/expiry pseudo-nodes surface subscription status in client lists (automatically skipped during Child node sync).

---

## 6. VPS Billing, Host Bandwidth Guard, Soft FUP & RRD Analytics

![RRD Traffic Analytics, Infrastructure Cost & Host Bandwidth Guard](../images/ui/en/ui-28-webhooks-billing-analytics.png)

- **Node Billing (`NodeBillingConfig`):** Tracks VPS provider, monthly cost, currency, renewal cycle, and currency totals across Master and all Child nodes.
- **Host Bandwidth Guard:** Monitors monthly host transfer caps—alerts at **`80%`** and automatically pauses/excludes nodes at **`95%`** until their billing-day cycle resets.
- **Traffic Multipliers, `speed_limit_mbps` & Soft `FUP`:** Per-inbound/per-node `traffic_multiplier`, subscription speed caps, Soft **Fair Usage Policy (`FUP`)** throttling instead of hard lockouts, and deferred `PendingNodeReset` queues for offline Child nodes (visible under the **Limits & Devices** tab).
- **RRD Time-Series Analytics:** Compact `traffic_timeseries.json` ring store tracks **`168` hourly**, **`90` daily** buckets, and daily top-500 subscriptions to render live SVG charts (`24h | 7d | 30d | 90d`) on the Dashboard.

---

## 7. Event Webhooks (HMAC-SHA256) & 1-Click Cloudflare WARP

![1-Click Cloudflare WARP / WARP+ Manager](../images/ui/en/ui-26-warp-manager-modal.png)

- **Event Webhooks:** Asynchronous dispatcher (`json`, `discord`, `telegram`) with 3 delivery retries, **`X-Tachyon-Signature: sha256=...`** HMAC headers, built-in SSRF blocking for private/loopback targets, and a delivery log (`/api/webhooks/deliveries`).
- **1-Click Cloudflare WARP / WARP+:** Registers WARP WireGuard accounts in one click (or imports manual keys / WARP+ license keys with 3-byte `reserved` decoding), provisions `warp-out`, applies routing presets (`ai`, `google`, `streaming`, `all`), and supports Anycast endpoint rotation.

---

## 8. Balancer Drawer Upgrades (`v0.5.0-rc.3`) & Native Telegram MTProxy Fake-TLS

| Balancer Builder: Scrollable Node Grid, Filter & Options Panel | Native Telegram MTProxy (Fake-TLS, `ee...`) |
| :---: | :---: |
| ![Balancer Builder v0.5.0-rc.3](../images/en/12-sub-modal-balancers.png) | ![Telegram MTProxy Fake-TLS in tachyon-ui](../images/protocols/en/proto-15-mtproto.png) |

- **Strict Manual Balancer Selection & Overlap Fix (`v0.5.0-rc.3`):**
  - Eliminated forced cascade injection into manual node lists (`auto` and custom balancers) and suppressed automatic generation of 60+ `country-*` groups whenever the subscription defines its own balancers.
  - Added an independently scrollable `.node-grid` (`max-height: 220px`) inside `.bal-drawer` so large node lists (120+) never overlap the **Options** panel, paired with an instant text filter and **All / Clear** buttons.
- **Native Telegram MTProxy Fake-TLS (`tachyon-core 0.7.0-rc.5+`):**
  - Added **`Telegram MTProxy (Fake-TLS)`** mode (`mode: "telegram"`, `fake_tls: true`, `domain`, optional `ad_tag`) on `mtproto` inbounds, exporting clean `tg://proxy?server=...&port=...&secret=ee...` links directly for official Telegram apps with no owned domain required. See [Protocol Guide 15: MTProto](protocols/15-mtproto.md).

---

[Previous: Chapter 11 — Complete UI Reference](11-ui-every-tab-and-button-guide.md) | [Back to Index](../../README.md) | [Next: 27-Protocol Catalog](protocols/README.md)
