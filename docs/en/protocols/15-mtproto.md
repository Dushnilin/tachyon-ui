# 15. MTProto (Telegram MTProxy Fake-TLS / Telegram WebSocket KWS / `tachyon-core` Tunnel)

| Parameter | Value |
| :--- | :--- |
| **Role in `tachyon-ui`** | Native **`Telegram MTProxy (Fake-TLS)`** + `tachyon-core ↔ tachyon-core` `Inbound`/`Outbound` tunnel + 1-click **Telegram WebSocket (KWS)** bridge |
| **L4 Transport** | `TCP` only (UDP is not supported). Outbound supports `""` (`mtproto`), `mtproxy`, and `telegram-ws` / `kws` (`wss://kws{dc}.web.telegram.org/apiws`) |
| **TLS / REALITY / ACME** | No own certificate or purchased domain is required: `Telegram MTProxy (Fake-TLS)` borrows any public TLS 1.3 domain (`www.microsoft.com` by default), while `telegram-ws` / `kws` connects over TLS to `kws{dc}.web.telegram.org` |
| **Status in `tachyon-core 0.7.0-rc.5`** | Full schema (`check`) and runtime (`run`) support for native `Telegram MTProxy Fake-TLS` (`mode: "telegram"`), KWS bridge, and core-to-core tunnels |

---

## Purpose and How It Works in `tachyon-core`

Starting with **`tachyon-ui v0.5.0-rc.3`** and **`tachyon-core 0.7.0-rc.5+`**, the **`mtproto`** protocol covers three distinct workflows:

1. **Native `Telegram MTProxy (Fake-TLS)` (`mode: "telegram"`, recommended for direct `tg://proxy` links in Telegram apps):**
   - A server `inbound` (`type: "mtproto"`) with `"mode": "telegram"` serves as a direct MTProxy endpoint for **official Telegram apps** (iOS, Android, Desktop, macOS).
   - Uses **Fake-TLS (`ee...`)** to mimic real TLS 1.3 traffic and transparently proxy unauthorized probes to a public masking domain (such as `www.microsoft.com`, `cloudflare.com`, or `dl.google.com`)—**no personal domain registration is needed**.
   - In `telegram` mode, `tachyon-ui` automatically exports a clean `tg://proxy?server=...&port=...&secret=ee...` link and **excludes** that Telegram-only proxy from general `sing-box`/`tachyon` VPN balancers so it never breaks regular VPN routing.
2. **Transparent Bridge for Regular Telegram Apps: `Telegram WebSocket (KWS)` (`telegram-ws` / `kws`):**
   - An `outbound` with `type: "mtproto"` and `"mode": "telegram-ws"` (or `"kws"` alias) acts as a transparent bridge for **standard Telegram apps** (on client `tachyon-core`, `Tachyon 2.0` routers, or egress VPS nodes)—**zero in-app proxy settings required**.
   - The core intercepts Telegram DC ranges (`DC1..DC5`) and Telegram domains, inspects the `obfuscated2` target DC header, and tunnels traffic over `wss://kws{dc}[-1].web.telegram.org/apiws` with automatic direct TCP fallback.
3. **Core-to-Core Tunneling (`Standard (mtproto)` / `Fast (mtproxy)`):**
   - A tunnel `inbound` (empty `mode` in core JSON) accepts **strictly 32 hexadecimal characters** (16 bytes) in `users[].secret` for encrypted `tachyon-core ↔ tachyon-core` relaying.

> [!IMPORTANT]
> **Key `tachyon-core 0.7.0-rc.5+` invariants:**
> - **Native `Telegram MTProxy (Fake-TLS)` (`mode: "telegram"`):** emits `"mode": "telegram"`, `"fake_tls": true`, `"domain": "<mask_domain>"`, optional 32-hex `"ad_tag"`, and `"users": [{ "secret": "ee<32hex><domain_hex>" }]`.
> - **Tunnel mode (`Standard` / `Fast`):** `inbounds[]` accepts only `listen`, `listen_port`, and `users: [{ "secret": "<32 hex>" }]`—the panel strips any `ee`/`dd` prefixes automatically when writing tunnel configs.
> - **`telegram-ws` / `kws` outbound:** `server`, `server_port`, and `secret` are **optional**—only `type`, `tag`, `mode`, and `tls: { "enabled": true }` (auto-injected by the panel) are required.

---

## Panel Form Screenshot

![MTProto Fake-TLS configuration form in tachyon-ui](../../images/protocols/en/proto-15-mtproto.png)

---

## Step-by-Step Setup in `tachyon-ui`

### Option A: Native `Telegram MTProxy (Fake-TLS)` — Direct `tg://proxy` Link

1. Open **Inbounds → Add** and select the **`mtproto`** protocol.
2. Keep the default preset **`Telegram MTProxy (Fake-TLS)`** (or select **`telegram`** mode manually).
3. Enter a public **Fake-TLS Masking Domain** (default `www.microsoft.com`; any reachable TLS 1.3 site works, no owned domain required).
4. Optionally paste your 32-hex **`AD Tag`** from `@MTProxybot` (leave blank if unused).
5. Click **`Fake-TLS (ee...)`** to generate a cryptographically strong `ee<32hex><domain_hex>` secret.
6. Save the inbound, assign it to a subscription, and click **`Apply`**. Ready-to-click `tg://proxy?...secret=ee...` links immediately appear in `?format=raw` feeds, subscription previews, and the 360° Inspector.

> [!NOTE]
> **Connecting through a `TPROXY` + `sniff` router:**
> If your phone or PC reaches the VPS `MTProxy Fake-TLS` port **through a router with `TPROXY` + TLS SNI sniffing enabled**, the router may inspect the Fake-TLS SNI (`www.microsoft.com`) and redirect packets to Microsoft instead of your VPS IP. Test `tg://proxy` directly over cellular 4G/5G or bypass TPROXY destination-override for your VPS IP (clients behind such routers already have `telegram-ws` KWS built into their subscription with zero proxy setup).

### Option B: 1-Click `Telegram WebSocket (KWS)` (Zero Config in Telegram App)

1. Click **`Telegram WebSocket (KWS)`** on the **Dashboard** quick actions, in **Outbounds (`#outbounds`)**, or via the Command Palette (`Ctrl+K`).
2. The panel provisions:
   - Outbound `telegram-ws` (`type: "mtproto"`, `mode: "telegram-ws"`, `tls: { enabled: true }`);
   - **2 separate route rules** inserted before `final`:
     1. `ip_cidr` matching Telegram data center ranges (`DC1..DC5`) → `telegram-ws`;
     2. `domain_suffix` matching Telegram domains (`telegram.org`, `t.me`, `tdesktop.com`, `telegram.me`, `telesco.pe`, `tdlib.org`) → `telegram-ws`.
3. Click **`Apply`** so `tachyon-core` activates the route.
4. To automatically inject this KWS bridge into client `sing-box` / `tachyon` profiles exported via `GET /sub/{sub_id}?format=singbox`, enable **`Telegram WebSocket (KWS) in Client Profiles`** (`sub_client_telegram_ws`) under **Settings → Default Subscription Profile**.

### Option C: `tachyon-core ↔ tachyon-core` Tunneling

#### Inbound

1. Open **Inbounds → Add** and select **`mtproto`**.
2. Pick **`MTProto Fast (mtproxy)`** or **`MTProto Standard`** (default TCP port `8467`).
3. Click **`32-hex`**, save, and apply.

#### Outbound

1. Go to **Outbounds → Add** and choose **`mtproto`**.
2. Select **`mode`**:
   - **`Standard (mtproto)`** or **`Fast (mtproxy)`**: provide the remote `tachyon-core` inbound **Server**, **Port**, and **Secret** (32 hex).
   - **`Telegram WebSocket (telegram-ws)`** / **`kws`**: leave **Server**, **Port**, and **Secret** blank if desired—the panel automatically appends `tls: { "enabled": true }` and forwards matched Telegram app traffic to `wss://kws{dc}.web.telegram.org/apiws`.

---

## Field, Toggle, and Parameter Reference

### Inbound

| Panel Field | `tachyon-core` JSON Key | Allowed Values / Default | Purpose |
| :--- | :--- | :--- | :--- |
| **Listen Address** (`inb-listen`) | `listen` | IPv4/IPv6; default `0.0.0.0` (or `::`) | Network interface listening for TCP |
| **Port** (`inb-port`) | `listen_port` | `1..65535`; preset `8464` (TG Fake-TLS) / `8467` (tunnel) | Inbound TCP port |
| **MTProto Mode** (`inb-mtp-mode`) | `mode` | `telegram` (`Telegram MTProxy Fake-TLS`), `""` (`Standard`), `mtproxy` (`Fast`) | Selects native Telegram client Fake-TLS proxy vs core-to-core tunnel |
| **Fake-TLS Domain** (`inb-mtp-domain`) | `domain` + `fake_tls: true` | Any reachable TLS 1.3 site (`www.microsoft.com`, `cloudflare.com`, etc.) | Only used in `telegram` mode; no owned domain needed |
| **AD Tag** (`inb-mtp-ad-tag`) | `ad_tag` | Optional 32 hex | Optional channel promotion tag from `@MTProxybot` (`telegram` mode only) |
| **MTProto Secret** (`inb-mtp-secret`) | `users[].secret` | `ee<32hex><domain_hex>` (Fake-TLS) or `32 hex` (tunnel) | Click **`Fake-TLS (ee...)`** to auto-encode the secret with the masking domain |
| **Client Link Framing** (`inb-mtp-trans`) | *(tunnel export only)* | `padded_intermediate`, `intermediate`, `abridged`, `full` | Automatically hidden in `telegram` mode |

### Outbound

| Panel Field | `tachyon-core` JSON Key | Allowed Values / Default | Purpose |
| :--- | :--- | :--- | :--- |
| **MTProto Mode** (`out-mtp-mode`) | `mode` *(when non-empty)* | `""` (`mtproto`), `mtproxy`, `telegram-ws`, `kws` | Selects core-to-core tunnel (`Standard` / `Fast`) vs native Telegram WebSocket bridge (`telegram-ws` / `kws`) |
| **Server** (`out-server`) | `server` | IP or domain (required for `mtproto`/`mtproxy`; optional for `telegram-ws`/`kws`) | Remote `tachyon-core` MTProto inbound host |
| **Port** (`out-port`) | `server_port` | `1..65535` (optional for `telegram-ws`/`kws`) | Remote `tachyon-core` TCP port |
| **Secret** (`out-mtp-secret`) | `secret` | Strictly 32 hex (optional for `telegram-ws`/`kws`) | Remote server secret (`ee...`/`dd...` auto-trimmed to 32 hex) |
| **TLS** *(auto for KWS)* | `tls` | `{ "enabled": true }` (auto-added) | Automatically enabled by the panel for `telegram-ws` and `kws` modes |

---

## Networking, TLS, and Firewall

- **TLS / REALITY / ACME:** Neither own TLS certificates nor an ACME domain are required. In `Telegram MTProxy (Fake-TLS)` mode, active probers receive the authentic TLS certificate of the masking domain (`www.microsoft.com`, etc.); under `telegram-ws`/`kws`, outbound TLS connects to `kws{dc}.web.telegram.org`.
- **Firewall:** The panel opens **only `TCP`** on `listen_port` (`8464/tcp` or `8467/tcp`). MTProto does not use UDP.
- **Application Scope:** `telegram-ws`/`kws` matches Telegram traffic only via the `ip_cidr` (`DC1..DC5`) and `domain_suffix` rules; other apps continue using your primary VPN outbound or `direct`.

---

## Subscription Export, Import, Compatible Clients, and Valid `tachyon-core` JSON

- **Subscription Export Formats (`GET /sub/{sub_id}?format=...`):**
  - **URI (`raw` / Base64):** exports clean `tg://proxy?server=...&port=...&secret=ee...` links when `mode == "telegram"`; exports 32-hex tunnel URIs with `transport`/`mode` query parameters otherwise.
  - **Client JSON (`singbox` / `tachyon` / `outbounds`):** `telegram`-mode inbounds are cleanly **omitted** from client VPN outbounds and balancers (because they serve the Telegram app directly); when `sub_client_telegram_ws` is enabled in **Settings**, the `telegram-ws` outbound plus its 2 split route rules are auto-injected.
  - **Clash Meta YAML and SIP008:** `mtproto` nodes are cleanly **skipped** (Clash/Mihomo does not support `mtproto` outbounds natively).
- **External Node URI Import:** `#outbounds` / external node parsers accept `tg://proxy?...`, `https://t.me/proxy?...`, and `mtproto://...` URIs.
- **Compatible Clients:** Official **Telegram apps (Desktop, iOS, Android, macOS)** directly via `tg://proxy` / `https://t.me/proxy` in Fake-TLS mode or transparently via `telegram-ws` (`KWS`), as well as `tachyon-core` and `Tachyon 2.0` router builds.

### Valid `tachyon-core` JSON Examples

#### Inbound (`inbounds[]`, native `Telegram MTProxy Fake-TLS`)

```json
{
  "type": "mtproto",
  "tag": "mtproto-faketls",
  "listen": "::",
  "listen_port": 8464,
  "mode": "telegram",
  "fake_tls": true,
  "domain": "www.microsoft.com",
  "users": [
    {
      "secret": "ee0123456789abcdef0123456789abcdef7777772e6d6963726f736f66742e636f6d"
    }
  ]
}
```

#### Inbound (`inbounds[]`, `tachyon-core` tunnel)

```json
{
  "type": "mtproto",
  "tag": "mtproto-in-8467",
  "listen": "::",
  "listen_port": 8467,
  "users": [
    {
      "secret": "0123456789abcdef0123456789abcdef"
    }
  ]
}
```

#### Outbound (`outbounds[]`, `mtproxy` mode to remote `tachyon-core`)

```json
{
  "type": "mtproto",
  "tag": "mtproto-out-fast",
  "server": "198.51.100.10",
  "server_port": 8467,
  "secret": "0123456789abcdef0123456789abcdef",
  "mode": "mtproxy"
}
```

#### Outbound (`outbounds[]`, native `telegram-ws` / `KWS` bridge)

```json
{
  "type": "mtproto",
  "tag": "telegram-ws",
  "mode": "telegram-ws",
  "tls": {
    "enabled": true
  }
}
```

---

## Diagnostics and Common Errors

| Symptom / Error | Cause | Resolution |
| :--- | :--- | :--- |
| Standard Telegram app cannot connect to `tg://proxy` link | Inbound is set to tunnel mode (`""` / `mtproxy`, 32-hex secret) instead of native Telegram Fake-TLS | Edit the inbound, switch **MTProto Mode** to **`Telegram MTProxy (Fake-TLS)`** (`telegram`), set masking domain (`www.microsoft.com`), generate an **`ee...`** secret, and click **Apply** |
| Connection hangs behind a `TPROXY` router with TLS sniffing | Router `sniff` inspects the Fake-TLS SNI (`www.microsoft.com`) and routes packets to Microsoft instead of your VPS | Test from cellular 4G/5G or exclude your VPS IP from TPROXY destination override (behind such routers, use `telegram-ws` KWS in your subscription) |
| Error `unknown mtproto inbound mode` or `unknown field 'domain'` | Older `tachyon-core` (< `0.7.0`) or `domain` passed on a tunnel-mode inbound | Upgrade `tachyon-core` via **Update Center** to `0.7.0+` or re-save the inbound through the UI |
| Startup error when configuring `telegram-ws` / `kws` in manual JSON | Missing `tls: { "enabled": true }` block on the outbound | Add `"tls": { "enabled": true }` or create the outbound via **`Telegram WebSocket (KWS)`** |
| Telegram route fails to match after manual edits | Combined `ip_cidr` + `domain_suffix` in a single rule, or **Apply** was not pressed | Click **`Telegram WebSocket (KWS)`** to generate the 2 split route rules cleanly and press **`Apply`** |

---

## See Also

- [Complete Guide](../00-complete-guide.md)
- [Protocols Encyclopedia](../09-protocols-encyclopedia.md)
- [UI Every Tab and Button Guide](../11-ui-every-tab-and-button-guide.md)
- [Protocol Catalog](./README.md)
- [14. Snell](./14-snell.md)
- [16. FPTN](./16-fptn.md)
