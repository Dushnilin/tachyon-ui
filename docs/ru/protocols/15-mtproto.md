# 15. MTProto (Telegram MTProxy Fake-TLS / Telegram WebSocket KWS / Туннель `tachyon-core`)

| Параметр | Значение |
| :--- | :--- |
| **Роль в `tachyon-ui`** | Нативный **`Telegram MTProxy (Fake-TLS)`** + туннель `Inbound` / `Outbound` (`tachyon-core ↔ tachyon-core`) + авто-мастер **Telegram WebSocket (KWS)** (`1-click`) |
| **L4-транспорт** | Только `TCP` (UDP не поддерживается). Outbound поддерживает режимы `""` (`mtproto`), `mtproxy` и `telegram-ws` / `kws` (`wss://kws{dc}.web.telegram.org/apiws`) |
| **TLS / REALITY / ACME** | Собственный сертификат или купленный домен **не требуются**: режим `Telegram MTProxy (Fake-TLS)` заимствует чужой публичный TLS 1.3 домен (по умолчанию `www.microsoft.com`), а `telegram-ws` / `kws` устанавливает TLS к `kws{dc}.web.telegram.org` |
| **Статус в `tachyon-core 0.7.0-rc.5`** | Полная поддержка нативного `Telegram MTProxy Fake-TLS` (`mode: "telegram"`), KWS-моста и туннелей в схеме (`check`) и рантайме (`run`) |

---

## Зачем нужен и как работает в `tachyon-core`

Начиная с **`tachyon-ui v0.5.0-rc.3`** и ядра **`tachyon-core 0.7.0-rc.5+`**, протокол **`mtproto`** поддерживает три практических сценария:

1. **Нативный `Telegram MTProxy (Fake-TLS)` (`mode: "telegram"`, рекомендуется для прямой ссылки `tg://proxy` в приложении Telegram):**
   - Серверный `inbound` `type: "mtproto"` со значением `"mode": "telegram"` работает как полноценный прокси для **официальных приложений Telegram** (iOS, Android, Desktop, macOS).
   - Протокол использует **Fake-TLS (`ee...`)** — маскирует трафик и ответы активным пробникам под обычный TLS 1.3 сайт (например, `www.microsoft.com`, `cloudflare.com`, `dl.google.com`). Покупать и настраивать собственный домен **не нужно**: при некорректном или неавторизованном TLS-запросе сервер прозрачно проксирует соединение на реальный домен маскировки.
   - При включённом режиме `telegram` панель автоматически экспортирует в подписку чистую ссылку `tg://proxy?server=...&port=...&secret=ee...` и **исключает** этот узел из общих VPN-балансировщиков (`sing-box` / `tachyon`), чтобы не мешать обычным VPN-маршрутам.
2. **Нативный обход блокировок для обычного Telegram без прокси в приложении: `Telegram WebSocket (KWS)` (`telegram-ws` / `kws`):**
   - Выходящий `outbound` `type: "mtproto"` со значением `"mode": "telegram-ws"` (или алиас `"kws"`) работает как локальный мост для **стандартного приложения Telegram** (на клиенте `tachyon-core`, роутере `Tachyon 2.0` или при каскаде) — **в самом Telegram никаких прокси настраивать не нужно**.
   - Ядро перехватывает исходящие MTProto-соединения на IP-диапазоны дата-центров Telegram (`DC1..DC5`) и домены Telegram, извлекает целевой DC из `obfuscated2`-заголовка и туннелирует трафик по стандартному защищённому WebSocket `wss://kws{dc}[-1].web.telegram.org/apiws` с откатом на прямой TCP.
3. **Туннель `tachyon-core ↔ tachyon-core` (`Standard (mtproto)` / `Fast (mtproxy)`):**
   - Классический серверный `inbound` (пустой `mode` в JSON ядра) принимает **строго 32 hex-символа** (16 байт) секрета в `users[].secret` и используется как высокоскоростной шифрованный релей между клиентским/роутерным и серверным `tachyon-core`.

> [!IMPORTANT]
> **Ключевые инварианты `tachyon-core 0.7.0-rc.5+`:**
> - **Режим `Telegram MTProxy (Fake-TLS)` (`mode: "telegram"`):** принимает `"mode": "telegram"`, `"fake_tls": true`, `"domain": "<маскировочный_домен>"`, опциональный 32-hex `"ad_tag"` и `"users": [{ "secret": "ee<32hex><domain_hex>" }]`.
> - **Режим туннеля (`Standard` / `Fast`):** в `inbounds[]` допускаются только `listen`, `listen_port` и `users: [{ "secret": "<32 hex>" }]` — панель автоматически нормализует секрет до 32 hex.
> - **Режим `telegram-ws` / `kws` (`Outbound`):** адрес `server`, порт `server_port` и `secret` **не обязательны** — достаточно `type`, `tag`, `mode` и `tls: { "enabled": true }` (панель добавляет `tls` автоматически).

---

## Скриншот формы в панели

![Форма настройки протокола MTProto Fake-TLS в tachyon-ui](../../images/protocols/ru/proto-15-mtproto.png)

---

## Пошаговая настройка в `tachyon-ui`

### Способ A: Нативный `Telegram MTProxy (Fake-TLS)` — прямая ссылка для Telegram

1. Откройте **Входящие (`Inbounds`) → Добавить** и выберите протокол **`mtproto`**.
2. Оставьте выбранным первый пресет **`Telegram MTProxy (Fake-TLS — для приложения Telegram)`** (или выберите режим **`telegram`** вручную).
3. Укажите **Домен маскировки Fake-TLS** (по умолчанию `www.microsoft.com`; свой домен покупать не нужно, подойдёт любой доступный публичный TLS 1.3 сайт).
4. При необходимости вставьте 32-hex **`AD Tag`** от `@MTProxybot` (если не нужен — оставьте пустым).
5. Нажмите **`Fake-TLS (ee...)`** — панель сгенерирует криптостойкий секрет вида `ee<32hex><hex_домена>`.
6. Сохраните инбаунд, добавьте/привяжите к подписке и нажмите **`Применить`**. Готовая ссылка появится в экспорте подписки (`?format=raw`), в 360°-инспекторе и в предпросмотре подписки как `tg://proxy?server=...&port=...&secret=ee...`.

> [!NOTE]
> **Подключение через роутер с `TPROXY` + `sniff`:**
> Если клиент на телефоне/ПК подключается к вашему VPS `MTProxy Fake-TLS` **через роутер с активным перехватом `TPROXY` и `sniff`**, роутер может прочитать SNI `www.microsoft.com` из Fake-TLS и ошибочно перенаправить трафик на сервер Microsoft вместо IP вашего VPS. Проверяйте ссылку `tg://proxy` напрямую через мобильную сеть или добавьте IP VPS в прямое правило без подмены назначения (за самим роутером с включённым `telegram-ws` / KWS в подписке Telegram работает и без настройки прокси).

### Способ B: `Telegram WebSocket (KWS)` в 1 клик (для всех клиентов без прокси)

1. Нажмите кнопку **`Telegram WebSocket (KWS)`** на **Дашборде** (в быстрых действиях), во вкладке **Исходящие (`#outbounds`)** или через палитру команд (`Ctrl+K`).
2. Панель автоматически создаст:
   - Outbound `telegram-ws` (`type: "mtproto"`, `mode: "telegram-ws"`, `tls: { enabled: true }`);
   - **2 отдельных правила маршрутизации** перед `final`:
     1. `ip_cidr`: подсети дата-центров Telegram `DC1..DC5` → `telegram-ws`;
     2. `domain_suffix`: домены Telegram (`telegram.org`, `t.me`, `tdesktop.com`, `telegram.me`, `telesco.pe`, `tdlib.org`) → `telegram-ws`.
3. Нажмите **`Применить`** для активации маршрута в `tachyon-core`.
4. Чтобы клиентские профили `sing-box` / `tachyon` (из подписок `GET /sub/{id}?format=singbox` или `tachyon`) **тоже автоматически получали KWS-мост для обычного Telegram**, включите тумблер **`Telegram WebSocket (KWS) в клиентских профилях`** в **Настройки → Подписки по умолчанию**.

### Способ C: Входящее и исходящее туннелирование `tachyon-core ↔ tachyon-core`

#### Входящее подключение (`Inbound`)

1. Откройте **Входящие (`Inbounds`) → Добавить** и выберите **`mtproto`**.
2. Выберите пресет:
   - **`MTProto Fast (mtproxy)`** — TCP-порт `8467`, режим ускоренного релея без лишнего фрейминга;
   - **`MTProto Standard`** — TCP-порт `8467`, режим с фреймингом.
3. Нажмите **`32-hex`**, сохраните и примените конфигурацию.

#### Исходящее подключение (`Outbound`)

1. Перейдите во вкладку **Исходящие (`Outbounds`) → Добавить** и выберите **`mtproto`**.
2. Выберите **Режим MTProto (`mode`)**:
   - **`Standard (mtproto)`** или **`Fast (mtproxy)`**: заполните `Сервер`, `Порт` и `Секрет` (32 hex) удалённого inbound `tachyon-core`.
   - **`Telegram WebSocket (telegram-ws)`** / **`kws`**: поля адреса, порта и секрета можно оставить пустыми — панель автоматически добавит `tls: { "enabled": true }` и пробросит локальный трафик Telegram на `wss://kws{dc}.web.telegram.org/apiws`.

---

## Разбор всех полей, переключателей и параметров

### Входящее подключение (`Inbound`)

| Поле в панели | Ключ `tachyon-core` JSON | Допустимые значения / дефолт | Назначение |
| :--- | :--- | :--- | :--- |
| **Адрес прослушивания** (`inb-listen`) | `listen` | IPv4/IPv6; дефолт `0.0.0.0` (или `::`) | Сетевой интерфейс прослушивания TCP |
| **Порт** (`inb-port`) | `listen_port` | `1..65535`; пресет `8464` (TG Fake-TLS) / `8467` (туннель) | Входящий TCP-порт |
| **Режим MTProto** (`inb-mtp-mode`) | `mode` | `telegram` (`Telegram MTProxy Fake-TLS`), `""` (`Standard`), `mtproxy` (`Fast`) | Выбор между прокси для приложения Telegram и туннелем ядро ↔ ядро |
| **Домен маскировки Fake-TLS** (`inb-mtp-domain`) | `domain` + `fake_tls: true` | Публичный TLS 1.3 домен (`www.microsoft.com`, `cloudflare.com` и др.) | Только для `mode: "telegram"`; свой домен покупать не нужно |
| **AD Tag** (`inb-mtp-ad-tag`) | `ad_tag` | Опционально, 32 hex | Рекламный тег канала от `@MTProxybot` (только для `mode: "telegram"`) |
| **Секрет** (`inb-mtp-secret`) | `users[].secret` | `ee<32hex><domain_hex>` (для Fake-TLS) или `32 hex` (для туннеля) | Кнопка **`Fake-TLS (ee...)`** собирает секрет с hex-доменом автоматически |
| **Фрейминг в клиентской ссылке** (`inb-mtp-trans`) | *(только экспорт туннеля)* | `padded_intermediate`, `intermediate`, `abridged`, `full` | Скрывается в режиме `telegram` (используется нативный Fake-TLS) |

### Исходящее подключение (`Outbound`)

| Поле в панели | Ключ `tachyon-core` JSON | Допустимые значения / дефолт | Назначение |
| :--- | :--- | :--- | :--- |
| **Режим MTProto** (`out-mtp-mode`) | `mode` *(если непустой)* | `""` (`mtproto`), `mtproxy`, `telegram-ws`, `kws` | Выбор между туннелем к `tachyon-core` (`Standard` / `Fast`) и нативным мостом Telegram WebSocket |
| **Сервер** (`out-server`) | `server` | IP/домен (обязателен для `mtproto`/`mtproxy`; опционален для `telegram-ws`/`kws`) | Адрес удалённого `tachyon-core` MTProto inbound |
| **Порт** (`out-port`) | `server_port` | `1..65535` (опционален для `telegram-ws`/`kws`) | TCP-порт удалённого `tachyon-core` |
| **Секрет** (`out-mtp-secret`) | `secret` | Строго 32 hex (опционален для `telegram-ws`/`kws`) | Секрет удалённого сервера |
| **TLS** *(авто для KWS)* | `tls` | `{ "enabled": true }` (добавляется автоматически) | Активируется панелью для режимов `telegram-ws` и `kws` |

---

## Сеть, TLS и файрвол

- **TLS / REALITY / ACME:** собственные сертификаты и купленный домен для `mtproto` не нужны. В режиме `Telegram MTProxy (Fake-TLS)` ядро подставляет активному пробнику сертификат указанного публичного домена (`www.microsoft.com` и т.п.), а при `telegram-ws`/`kws` открывает TLS к `kws{dc}.web.telegram.org`.
- **Файрвол:** панель открывает **только `TCP`** на порту `listen_port` (например, `8464/tcp` или `8467/tcp`). UDP для MTProto не используется.
- **Трафик приложений:** `telegram-ws`/`kws` перехватывает только трафик Telegram по правилам `ip_cidr` (DC1–DC5) и `domain_suffix`; остальные сайты продолжают идти через основной VPN-туннель или `direct`.

---

## Экспорт и импорт подписок, совместимые клиенты и валидный JSON `tachyon-core`

- **Экспорт подписок (`GET /sub/{sub_id}?format=...`):**
  - **URI (`raw` / Base64):** для `mode: "telegram"` генерируется чистая ссылка `tg://proxy?server=...&port=...&secret=ee...` (готовая для мгновенного открытия в приложении Telegram); для туннельного режима — ссылка с 32-hex секретом и параметрами `transport`/`mode`.
  - **Клиентский JSON (`singbox` / `tachyon` / `outbounds`):** узлы в режиме `telegram` **не включаются** в VPN-outbound'ы и балансировщики клиента (поскольку предназначены только для самого мессенджера Telegram); при включённом тумблере `sub_client_telegram_ws` в `#settings` автоматически инжектится outbound `telegram-ws` с 2 раздельными правилами маршрутизации (`ip_cidr` DC1–DC5 и `domain_suffix`).
  - **Clash Meta YAML и SIP008:** ноды `mtproto` корректно **пропускаются** (Clash/Mihomo не поддерживает тип `mtproto` нативно).
- **Импорт внешних нод:** в `#outbounds` / внешних нодах поддерживается парсинг ссылок `tg://proxy?...`, `https://t.me/proxy?...` и `mtproto://...`.
- **Совместимые клиенты:** официальные клиенты **Telegram (Desktop, iOS, Android, macOS)** через прямую ссылку `tg://proxy` / `https://t.me/proxy` в режиме `Fake-TLS` либо автоматически без настроек через `telegram-ws` (`KWS`), а также `tachyon-core` и роутерные сборки `Tachyon 2.0`.

### Примеры валидного JSON `tachyon-core`

#### Inbound (`inbounds[]`, нативный `Telegram MTProxy Fake-TLS`)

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

#### Inbound (`inbounds[]`, туннель `tachyon-core ↔ tachyon-core`)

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

#### Outbound (`outbounds[]`, режим `mtproxy` к `tachyon-core`)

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

#### Outbound (`outbounds[]`, нативный мост `telegram-ws` / `KWS`)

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

## Диагностика и частые ошибки

| Симптом / ошибка | Причина | Решение |
| :--- | :--- | :--- |
| Ссылка `tg://proxy` не подключает обычное приложение Telegram | Выбран режим туннеля (`""` / `mtproxy`) с 32-hex секретом вместо нативного прокси Telegram | Откройте инбаунд в панели, выберите режим **`Telegram MTProxy (Fake-TLS)`** (`telegram`), задайте домен маскировки (`www.microsoft.com`), сгенерируйте секрет кнопкой **`Fake-TLS (ee...)`** и примените настройки |
| При проверке с домашней сети за роутером прокси «висит» на рукопожатии | Роутерный TPROXY со включённым `sniff` перехватывает SNI `www.microsoft.com` и отправляет пакет в Microsoft вместо VPS | Проверяйте с мобильного интернета (4G/5G) или добавьте IP VPS в исключения TPROXY на роутере (на самом роутере используйте `telegram-ws` KWS в подписке) |
| Ошибка `unknown mtproto inbound mode` или `unknown field 'domain'` при ручном редактировании JSON | Устаревшая версия `tachyon-core` (< `0.7.0`) либо в `Standard`/`Fast` инбаунд переданы лишние поля | Обновите ядро через **Центр обновлений** до актуальной ветки `0.7.0+` или сохраните форму через UI панели |
| Ошибка при запуске `telegram-ws` / `kws` в ручном JSON | Отсутствует блок `tls: { "enabled": true }` на outbound | Добавьте `"tls": { "enabled": true }` или создайте outbound кнопкой **`Telegram WebSocket (KWS)`** |
| Правило Telegram в маршрутах не срабатывает после старых правок | Использовано комбинированное правило вместо раздельных `ip_cidr` и `domain_suffix`, либо не нажата кнопка **`Применить`** | Нажмите **`Telegram WebSocket (KWS)`** для автосоздания 2 корректных правил и выполните **`Применить`** |

---

## См. также

- [Каталог протоколов](README.md)
- [Энциклопедия протоколов](../09-protocols-encyclopedia.md)
- [14. Snell](14-snell.md)
- [16. FPTN](16-fptn.md)
