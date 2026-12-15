# История изменений Tachyon-UI

## v0.5.16 (2026-12-15)

Патч-релиз UX/UI: гибкая сортировка таблицы подписок.

### Новые возможности
- **Сортировка таблицы подписок (`src/ui.html`, `ui_version: 20261215-v68`):**
  - Добавлена сортировка списка подписок по столбцам с помощью кликабельных заголовков таблицы (`ID подписки`, `Клиенты`, `Страны / Протоколы`, `Состав`, `Устройства и Лимиты`, `Балансировщики`) и выпадающего списка в панели фильтров (`#sub-sort-by`, `#sub-sort-dir`).
  - Реализована естественная регистронезависимая алфавитная сортировка клиентов и ID подписок (`localeCompare`, кириллица и латиница).
  - В столбце **«Устройства и Лимиты»** клик по заголовку сортирует по времени окончания (активные и истёкшие сроки вверху, далее неактивированные «До 1-го входа», бессрочные — всегда внизу), а встроенные переключатели позволяют в один клик переключиться на **«Срок»**, **«Устр.»** или **«Трафик»** (а также на **«Лимит трафика»** через селектор).
  - Сортировка применяется ко всему отфильтрованному списку до пагинации, сбрасывает текущую страницу на первую и сохраняет выбранное поле и направление в `localStorage`.

## v0.5.15 (2026-12-15)

Функциональный релиз кластерного управления: автосинхронизация стоимости и параметров VPS, централизованные политики маршрутизации с контролем дрифта, поэтапное обновление кластера с автоматическим откатом и отказоустойчивый Telegram-бот (Active/Standby HA).

### Новые возможности
- **Автоматическая синхронизация параметров VPS с Child на Master (`#8`):**
  - При подключении управляемого сервера и при периодическом опросе Master автоматически получает с дочернего узла название провайдера, стоимость и валюту VPS, дату и период оплаты, лимиты и фактическое потребление трафика, а также настройки Host Bandwidth Guard.
  - Ручные изменения на Master сохраняют приоритет над синхронизированными значениями; в карточке ноды добавлена кнопка ручной синхронизации и сброса переопределений.
- **Централизованные политики маршрутизации для групп серверов (`#7`):**
  - Добавлены общие профили маршрутизации с привязкой к группам серверов, странам или конкретным нодам (на основе эталонной конфигурации Master или выбранного узла).
  - Поддержан маппинг тегов входящих/исходящих подключений, локальные исключения, предпросмотр изменений (dry-run diff), массовое применение в один клик с автоматическим откатом на узле при ошибке ядра и периодический контроль расхождений (drift).
- **Последовательное обновление UI и ядра кластера с откатом (`#5`):**
  - В интерфейсе нод и API добавлено поэтапное обновление `tachyon-core` и `tachyon-ui` на выбранных серверах по одному с проверкой доступности после каждого узла и возможностью отмены очереди.
  - Перед обновлением сохраняется резервная копия предыдущего бинарника; при сбое запуска или проверки здоровья выполняется автоматический откат.
- **Кластерное управление через единого Telegram-бота и отказоустойчивость Active/Standby (`#6`):**
  - В меню `/admin` Telegram-бота на Master добавлено управление всем кластером: сводка и карточки серверов, диагностика, удалённые логи, синхронизация, проверка дрифта и подтверждённые перезапуски/обновления.
  - Добавлена опция скрытия локального Telegram-бота на дочерних Child-панелях и резервирование Active/Standby с автосинхронизацией топологии, автоматическим перехватом управления при недоступности Master и защитой от Split-Brain.

## v0.5.14 (2026-12-14)

Функциональный и патч-релиз: выбор исходящего маршрута для Telegram Bot API и режим регистрации исключительно по приглашениям.

### Новые возможности
- **Маршрутизация запросов Telegram Bot API через выбранный исходящий канал:**
  - В настройках Telegram-бота добавлен выбор исходящего профиля (`api_outbound_tag`), включая `direct`, явные исходящие подключения, балансировщики и туннели.
  - Для выбранного маршрута автоматически поднимается локальный SOCKS5-мост и добавляется правило маршрутизации, через которое отправляются вызовы API, загрузка файлов и отправка резервных копий администраторам без необходимости проксировать весь трафик хоста.
- **Режим бота «Только по приглашениям» (`invite_only`):**
  - Включение режима отключает платёжный, тарифный, триальный и реферальный функционал: скрывает кнопки пополнения, тарифов, пробного доступа и реферальной программы в интерфейсе бота, убирает платёжные команды из меню Telegram, отклоняет соответствующие команды/коллбэки и подавляет уведомления о пополнении баланса.
  - Основной точкой входа и активации доступа остаётся ввод/активация инвайт-кода.

## v0.5.13 (2026-12-14)

Функциональный релиз: поиск страны для inbound, импорт outbound по share-ссылке и URL подписки, неразрушающая автомаскировка панели и протоколов за Nginx (`drop-in`), расширенный `XHTTP` `packet-up` (`GET`/заголовки) и исправление регистрации WARP/MASQUE.

### Новые возможности
- **Поиск страны при создании и редактировании inbound (`src/ui.html`):**
  - В модальном окне inbound (`#inb-country`) и правой панели быстрого редактирования (`#drawer-inb-country`) обычный `<select>` заменён на поисковый combobox (`.country-combo`) с SVG-флагами.
  - Реализована регистронезависимая фильтрация по двухбуквенному коду (`DE`, `NL`, `US` и др.), русскому и английскому названию с приоритетом точного совпадения по коду.
  - При открытии списка срабатывает автофокус в поле поиска; поддержаны выбор с клавиатуры (`ArrowUp` / `ArrowDown` / `Enter` / `Escape`) и быстрый набор символов с кнопки выбора.
- **Импорт outbound по ссылке и подписке (`src/sub_gen.rs`, `src/api.rs`, `src/ui.html`):**
  - Добавлены серверные эндпоинты `POST /api/outbounds/parse-link` и `POST /api/outbounds/batch-create`, а также парсеры `parse_outbound_uri_single`, `parse_outbound_import_text` и загрузчик `fetch_subscription_text_for_outbound_import`.
  - Поддерживается импорт одиночных share-ссылок (`vless://`, `vmess://`, `trojan://`, `ss://` SIP002 и legacy Base64, `hy2://` / `hysteria2://`, `tuic://`, `anytls://`, `naive*`, `wg://` / `awg://`, `socks://`) с предзаполнением всех полей формы (включая тег и описание из `#...`) через синхронный `applyOutboundRecordToForm()`.
  - Поддерживается импорт подписок (`http://` / `https://`, открытый список URI, Base64, JSON) с фильтрацией и выбором одного или нескольких серверов с автоматической дедупликацией тегов и понятными ошибками формата/сети/HTML-ответа.
- **Автомаскировка панели и протоколов за Nginx в неразрушающем режиме `drop-in` (`src/store.rs`, `src/acme_mgr.rs`, `src/api.rs`, `src/setup_wizard.rs`, `src/ui.html`):**
  - Добавлен режим `nginx_mode: "dropin"` (по умолчанию) / `"full"` и per-inbound флаг `behind_nginx` в `tachyon-ui.yaml`.
  - Генератор Nginx формирует отдельные drop-in файлы `tachyon-managed/http.conf` и `tachyon-managed/stream.conf` с изолированными переменными `$tachyon_conn_upgrade` и `$tachyon_backend_sni`, подключаемыми в основной `nginx.conf` через маркерные блоки `# BEGIN TACHYON MANAGED ... # END TACHYON MANAGED ...` без перезаписи пользовательских сайтов и существующих `stream {}` блоков, с проверкой `nginx -t` и автоматическим откатом.
  - Добавлен переключатель «Прятать этот инбаунд за Nginx» (`#inb-behind-nginx`) при создании/редактировании инбаунда, автоподбор реально свободного порта на `127.0.0.1` (`GET /api/inbounds/free-internal-port`, с проверкой сокета на ОС), профили `unified_443_front` / `reverse_proxy` в Универсальном Мастере настройки и безопасное отключение маскировки (`POST /api/domain/disable-nginx`) с очисткой управляемых блоков и возвратом инбаундов.
- **Расширенный транспорт `XHTTP` и профиль экспорта `?format=xray` (`src/api.rs`, `src/config_gen.rs`, `src/sub_gen.rs`, `src/ui.html`):**
  - Добавлены поля `XHTTP` `packet-up` (`uplink_http_method`, `uplink_data_placement`, `uplink_data_key`, `uplink_chunk_size`, `sc_*`, `no_sse_header`, `server_max_header_bytes`), быстрый пресет `vless_xhttp_cdn_get` и формат экспорта подписок `?format=xray`.
- **OpenAPI и UI:** в `src/openapi.rs` добавлены новые маршруты; `ui_version` обновлён до `20261214-v67`.

### Исправления
- **Валидация и частичная регистрация Cloudflare WARP / MASQUE (`src/core_mgr.rs`, `src/api.rs`, `src/ui.html`):** при ошибке регистрации или невалидных ключах MASQUE панель сохраняет рабочий WireGuard-профиль и возвращает диагностику `masque_error` вместо сохранения некорректного аутбаунда.
- **Улучшения разбора share-ссылок (`src/sub_gen.rs`):** для `trojan://` TLS включается по умолчанию (если не указан `security=none`), исправлена регистронезависимая проверка схемы в TLS-секции, добавлена поддержка `vmess://` (`scy`, `alpn`, `fp`, транспорты `ws` с `Host`, `grpc`, `http`, `httpupgrade`, `xhttp`), `hy2://` (`mport`, `upmbps`, `downmbps`) и `tuic://` (`udp_relay_mode`, `reduce_rtt`).

## v0.5.12 (2026-12-13)

Патч-релиз с исправлением изоляции контекста сертификатов при генерации подписок и профилей для удалённых `Child`-нод в кластере `Master ↔ Child`.

### Исправления
- **Изоляция `CertLookupCtx::remote()` при экспорте Child-нод (`src/sub_gen.rs`):**
  - В `CertLookupCtx` добавлен флаг `allow_local_fs` (`true` в `CertLookupCtx::new`, `false` в `CertLookupCtx::remote`), а `resolve_cert_info_for_inbound()` теперь возвращает `None` при `!ctx.allow_local_fs` и отсутствии inline `certificate_pem`.
  - Устранена ошибка, при которой при совпадении стандартного пути сертификата (`/opt/tachyon-ui/data/cert.pem`) на Master и Child мастер читал собственный локальный сертификат с диска и перезаписывал `sni` дочернего TLS-инбаунда (в частности `hysteria2`) доменом Master вместо `tls.server_name` дочерней ноды.
  - Добавлен регрессионный тест `test_managed_child_tls_export_never_reads_master_cert_at_same_path`.

## v0.5.11 (2026-12-11)

Патч-релиз со сквозным выравниванием и проверкой всех 23 прокси-протоколов (инбаунды, клиенты и все типы исходящих) относительно валидатора `tachyon-core`.

### Исправления
- **Полное выравнивание формы исходящих и загрузки/сохранения для всех протоколов (`src/ui.html`, `ui_version: 20261209-v66`):**
  - Исправлено «залипание» селектов и пропуск пустых значений в `editOutbound()` (в т.ч. `out-tls-fp` больше не сбрасывается на `chrome` при значении `none`, исправлено чтение `s1`/`s2` у `amneziawg`), переведена на по-протокольный словарь `extractExtraOutboundSettings()`, а `saveOutbound()` явно удаляет (`delete`) очищенные ключи из настроек.
  - В клиентском модале (`editClient` / `saveClient`) добавлена нормализация `vision` → `xtls-rprx-vision` и автоматический сброс `flow` для VLESS с не-TCP транспортом.
  - Для исходящих добавлены и выровнены поля: `vless` (`encryption`), `hysteria2` (`up_mbps`/`down_mbps`/`obfs`/`server_ports`/`hop_interval*`), `tuic` (`udp_relay_mode`/`zero_rtt_handshake`/`heartbeat`), `anytls` (`idle_session_*`/`min_idle_session`), `shadowtls` (`version` + TLS), `snell` (`version`/`psk`), `naive` (`quic` + исправлено сохранение `username`/`password`), `mieru` (`transport`/`multiplexing` + сохранение `username`/`password`), `masque` (`profile: standard|cloudflare`, `uri`, `ip`, `mtu`, `keep_alive_period`, `idle_timeout`, `private_key`, `public_key`), `trusttunnel` (`username`/`quic`), `openconnect` (`flavor`/`username`/`cookie`/`mtu` строкой/`ip`), `fptn` (`username`/`sni`/`obfuscation` без объекта `tls`), `wdtt` (`raw_port`), `amneziawg` 2.0 (`s3`/`s4`/`i1`–`i5`).
  - В TLS-секции исходящих добавлены `ech` (`tls.ech.enabled`) и REALITY ML-KEM-768 (`tls.reality.support_x25519mlkem768`), в транспорт `vless`/`vmess`/`trojan` добавлен `quic` и выровнен формат `Host` для `ws` (`headers.Host`) и `http` (`host: [...]`).
- **Совместимость с валидатором `tachyon-core` (`src/config_gen.rs`):**
  - В `build_outbound_record_json()` добавлены: миграция `snell` (`password` → `psk`, нормализация `version`), очистка пустых `i1`–`i5` и нулевых `s3`/`s4` у `wireguard`/`amneziawg`, удаление объекта `tls` у `fptn`, преобразование `openconnect.mtu` в строку, нормализация `masque.profile` (`warp` → `cloudflare`), миграция `tls.reality.pq_key` → `support_x25519mlkem768: true`, очистка `downloadSettings` у исходящего `xhttp` и пустого `vless.encryption`.
  - Добавлены юнит-тесты `outbound_snell_normalizes_psk_and_version` и `outbound_all_extended_protocols_preserve_configured_fields`.

## v0.5.10 (2026-12-11)

Патч-релиз с добавлением выбора режима передачи `XHTTP` в форме исходящих подключений и исправлением сохранения значения `flow = none` для VLESS.

### Исправления
- **Исходящие подключения VLESS / VMess / Trojan с транспортом `xhttp` (`src/ui.html`, `src/config_gen.rs`):**
  - В форме добавления и редактирования исходящего подключения добавлен выбор режима передачи **Режим XHTTP** (`mode`: `auto`, `packet-up`, `stream-up`, `stream-one`) и опциональное поле **XHTTP Padding Bytes** (`x_padding_bytes`).
  - Реализовано динамическое отображение полей транспорта по выбранному типу (`Path` / `Host` для `ws` / `httpupgrade` / `xhttp` / `http`, `gRPC Service Name` для `grpc`, `Режим XHTTP` и `XHTTP Padding Bytes` для `xhttp`) и сохранение `downloadSettings` при редактировании.
  - В `build_outbound_record_json` (`src/config_gen.rs`) добавлена очистка пустых строковых полей `transport` для `xhttp`.
- **Исходящие VLESS — сохранение `flow = none` (`src/ui.html`, `src/config_gen.rs`):**
  - В `editOutbound` поле `#out-flow` теперь выставляется явно всегда, поэтому при `none` оно больше не откатывается на первую опцию `xtls-rprx-vision` при повторном открытии формы (и корректно нормализует короткое значение `vision`).
  - В `saveOutbound` при выборе `none` или не-TCP транспорта (`xhttp`, `ws`, `grpc`, `httpupgrade`, `http`) поле `settings.flow` явно удаляется; в UI при выборе не-TCP транспорта селект `Flow` автоматически сбрасывается на `none`, блокируется и показывает подсказку, что XTLS Vision работает только с транспортом TCP.
  - В `build_outbound_record_json` (`src/config_gen.rs`) добавлена серверная очистка пустого `flow` и несовместимого `flow` на не-TCP транспортах для VLESS-исходящих; обновлена версия `ui_version` (`20261209-v65`) и добавлены автотесты `vless_xhttp_outbound_preserves_mode_and_strips_vision_flow` и `vless_tcp_outbound_keeps_vision_flow_and_drops_empty_flow`.

## v0.5.9 (2026-12-11)

Патч-релиз с исправлением экспорта клиентских конфигураций и QR-кодов для AmneziaWG / WireGuard и валидации параметров обфускации.

### Исправления
- **AmneziaWG / WireGuard — QR-код, конфигурация `.conf` и формат `vpn://`:**
  - В окне «Поделиться клиентом» для протоколов `AmneziaWG` и `WireGuard` теперь по умолчанию отображается QR-код и текст конфигурации в стандартном INI-формате (`.conf`), готовый к импорту в официальное приложение AmneziaWG, добавлен переключатель в формат `AmneziaVPN (vpn://)` и кнопка скачивания готового `.conf`-файла.
  - При экспорте клиентских конфигураций автоматически восстанавливается публичный ключ сервера по приватному ключу, если он не был сохранён отдельно.
- **Пресеты AmneziaWG 1.0 и 2.0:**
  - Исключена генерация несовместимых комбинаций размеров отступов handshake-пакетов при автосоздании серверов по пресетам.

## v0.5.8 (2026-12-10)

Патч-релиз с автоматической синхронизацией адреса дочерней ноды на мастере при переходе с IP на домен, смене `tls_domain`, `web_tls_mode` или веб-профиля.

### Исправления
- **Дочерние ноды — автосинхронизация домена, TLS-режима и веб-профиля на мастере (`src/cluster.rs`, `src/api.rs`, `src/ui.html`):**
  - Добавлена функция `build_child_url_candidates`, формирующая список кандидатов нового URL дочерней ноды по `panel_url`, домену, профилю (`unified_443_native`, `unified_443_front`, `native_80_443`, `reverse_proxy`, `reality_self_steal`, `dual_single_port`), `web_https_port` / `listen_port` и сохранённому `web_base_path` с фильтрацией loopback/wildcard адресов.
  - `PUT /api/settings` и `POST /api/domain/apply-profile` (`handle_domain_apply_profile`) теперь возвращают актуальный `panel_url` (единообразно с `POST /api/tls/issue-acme`).
  - В `handle_managed_node_proxy` после успешных `PUT settings`, `POST domain/apply-profile` и `POST tls/issue-acme` мастер проверяет кандидатов через `GET /api/status`: при ответе `2xx` переключает `rn.url` на новый доменный URL; если кандидаты ещё недоступны (например, DNS не обновился), сохраняет рабочий старый IP-адрес, а если старый адрес перестал отвечать (например, включились `web_domain_only` или HTTPS-редирект) — автоматически переключает `rn.url` на новый доменный URL и возвращает `master_node_url_updated`.
  - В `ui.html` (`saveSettings`, `applyDomainProfile`, `issueAcmeTls`, `ui_version: 20261209-v64`) при работе с дочерней нодой (`activeNodeId > 0`) обновляется список `masterNodes` и отображается новый URL в уведомлении.
  - Добавлены автотесты `cluster::tests::test_build_child_url_candidates` и `api::tests::test_managed_node_proxy_syncs_child_web_domain_change`.

## v0.5.7 (2026-12-09)

Патч-релиз с исправлением встроенного генератора QR-кодов по стандарту ISO/IEC 18004 и проброса ключа доступа `?k=<portal_key>` на веб-портале подписки в режиме `sub_portal_guard = secret_key`.

### Исправления
- **Генератор QR-кодов ISO/IEC 18004 (`src/sub_gen.rs`, `src/ui.html`):**
  - Исправлены обе копии Format Information (`0x77C4`, ECC Level L, Mask 0), таблица координат и правила пропуска Alignment Patterns для версий 1–20 (`alignPos`), кодирование 18-битной Version Information `BCH(18,6)` для версий ≥ 7, зигзаг-размещение данных и multi-block Reed-Solomon интерливинг (`ecSpec`) в портале подписки и админ-панели.
  - Убрана обрезка строки на 260 символах в `sub_gen.rs` (поддерживается полная ёмкость до 858 байт UTF-8) и гарантирована белая рамка Quiet Zone ≥ 4 модулей (`Math.max(margin, cellSize * 4)`).
- **Режим `sub_portal_guard = secret_key` (`src/sub_gen.rs`, `src/ui.html`, `src/api.rs`):**
  - В `build_subscription_portal_html_with_grant` передаются поля `sub_portal_guard` и `portal_key` (только при `secret_key`). В скрипте портала `Portal.init()` и `Portal.activeUrl()` автоматически подставляют `?k=<portal_key>` в ссылку подписки, главный QR-код, клиентские deep-link'и и запросы `/unbind-device`.
  - В окне ссылок подписки админки (`showSubLinks`) главный полиморфный URL и QR-код при `sub_portal_guard = secret_key` также включают `?k=<portal_key>`.
  - Синхронизирован `ui_version` (`20261209-v63`), добавлен тест `test_subscription_portal_html_preserves_portal_key_for_secret_guard`.

## v0.5.6 (2026-12-09)

Патч-релиз с исправлениями управления дочерними нодами с мастера и строгого HTTP → HTTPS редиректа в режиме `Unified 443 Front`.

### Исправления
- **Дочерние ноды — синхронизация `web_base_path` на мастере (`src/cluster.rs`, `src/api.rs`, `src/ui.html`):**
  - Добавлена `replace_node_url_base_path`, а в `handle_managed_node_proxy` после успешного `PUT /api/settings` (с изменением `web_base_path`) или `POST /api/settings/randomize-base-path` мастер автоматически обновляет `url` дочерней ноды в `remote_nodes` и сохраняет стор — связь с дочерней нодой больше не теряется.
  - В `ui.html` (`saveSettings`, `randomizeAndApplyBasePath`) при активной дочерней ноде (`activeNodeId > 0`) смена `web_base_path` больше не редиректит окно браузера мастера (`location.href`), а обновляет `masterNodes` и продолжает работу в том же окне.
- **Строгий HTTP → HTTPS редирект на `Primary` при `Unified 443 Front` (`src/acme_mgr.rs`, `src/api.rs`, `src/ui.html`):**
  - В `build_domain_profile_plan`, мастере настройки в `ui.html` и `/api/domain/apply-profile` профили `unified_443_native` и `native_80_443` сохраняют или автоматически включают `web_tls_mode: "https"` при подключённом CA-сертификате (или уже активном `https`, и при успешном выпуске ACME-сертификата, если явно не выбран `http`), не блокируя первичную настройку по HTTP до получения сертификата.
  - В `handle_conn` для `ListenerRole::Primary` включён редирект `301 HTTP → HTTPS` не только при `web_tls_mode = https/tls`, но и при legacy `auto` с профилями `unified_443_native` / `native_80_443`, заданным доменом и CA-подписанным сертификатом. Локальные прокси-запросы от `UnifiedFront443` (`127.0.0.1` + `X-Forwarded-Proto: https`) продолжают проходить напрямую без редиректа.
- **Дочерние ноды — предпросмотр сайта и кнопка «Открыть» (`src/ui.html`, `src/api.rs`):**
  - Добавлены клиентские хелперы `rewriteNodeApiPath`, `nodeApiUrl` и `getNodePublicSiteUrl`, которые автоматически направляют запросы панели в `/api/nodes/:id/proxy/...` при активной дочерней ноде (`activeNodeId > 0`).
  - В мастере настройки публичного сайта (вкладка 1) предпросмотр `iframe#site-preview-iframe` теперь загружается с выбранной дочерней ноды через прокси мастера (`/api/nodes/:id/proxy/api/site/preview`), а кнопка «Открыть» (`#site-preview-ext-link`) формирует внешний URL дочерней ноды на основе её собственного `web_domain` / `tls_domain` / `host` / порта и базового пути (с добавлением `?decoy=1`, если `web_base_path` пустой) вместо адреса мастера.
  - Настроенный домен ноды (`web_domain` / `tls_domain`) в `GET /api/site/preview` теперь имеет приоритет над заголовком `Host` при формировании `preview_host`.
- **Проксирование мастера к дочерней ноде (`handle_managed_node_proxy` в `src/api.rs`):**
  - Запросы `site/*` включены в таймаут длительных операций `long_op`.
  - Для `site/preview` (`text/html`), `core/metrics` (`text/plain; version=0.0.4`) и бинарных ответов `backup/full` / `backup/download` (`application/octet-stream`) реализована сквозная передача ответа без JSON-обёртки; прямые вызовы `/api/backup/full`, `/api/backup/restore` и `/api/core/metrics` в UI переведены на `nodeApiUrl(...)`.
  - Синхронизирован `ui_version` (`20261209-v62`), добавлены автотесты проксирования HTML-ответа `/proxy/site/preview`, автосинхронизации `web_base_path` дочерней ноды и авто-HTTPS редиректа при `unified_443_native`.

## v0.5.5 (2026-12-09)

### Строгий HTTPS-редирект, изоляция панели по домену и автозагрузка в установщике
- **HTTP → HTTPS редирект на основном порту панели (`tls_srv.rs`, `api.rs`)**:
  - При `web_tls_mode = "https"` основной listener панели принимает открытые HTTP-запросы через `accept_auto_tls(..., "auto")` и отдаёт `301 Moved Permanently` на `https://...` (сохраняя без редиректа `/.well-known/acme-challenge/`, проксированные запросы с `X-Forwarded-Proto: https` и локальный loopback `127.0.0.1` / `::1`).
  - В профиле `unified_443_native` убран принудительный сброс `web_tls_mode` из `"https"` обратно в `"auto"`.
- **Изоляция панели по домену (`web_domain_only`, `ui_version: 20261209-v60`)**:
  - Добавлена настройка `PanelSettings::web_domain_only` и тумблер в интерфейсе «Доступ только по домену (скрывать по IP)». При включении запросы к панели по IP-адресу или постороннему `Host` (на `:80`, `:443` и основном порту панели) получают страницу-заглушку без раскрытия домена в заголовке `Location`, тогда как доступ с `127.0.0.1` / `::1` и подписки сохраняются.
  - После успешного выпуска ACME-сертификата (`POST /api/tls/issue-acme`) автоматически включаются `web_tls_mode = "https"` и `web_domain_only = true` (для всех профилей, кроме внешнего NGINX), обновлена пересборка конфига листенера через `build_listener_config_for_store` и добавлен возврат актуального `panel_url` в UI.
- **Улучшения установщика (`install.sh`)**:
  - Исправлена установка одной командой на чистый сервер (`bash <(curl -Ls .../install.sh)` и `curl ... | bash` с `set -u`): защищено определение `SCRIPT_DIR` при пустом `BASH_SOURCE[0]`, добавлен `tar` в список обязательных утилит, а при отсутствии локального бинарника `tachyon-ui` скрипт автоматически определяет архитектуру (`amd64` / `arm64`) и скачивает релиз из `GitHub Releases` (`TACHYON_UI_VERSION` поддерживается).
  - Команда `tachyon-panel reset-path` получила полную поддержку `tachyon-ui.yaml` (ранее работала только с JSON) и дополнительно сбрасывает `web_domain_only: false` и `web_tls_mode: auto` для аварийного восстановления доступа по SSH.

## v0.5.4 (2026-12-07)

### Полная матрица пресетов для всех 23 протоколов и исправления CDN/xHTTP
- **Исправление маршрутизации CDN + VLESS xHTTP на едином фронте `:443`**:
  - `unified_front.rs` теперь собирает `local_tls_domains` из активных CDN/Worker ролей и L7-транспортов (`host` / `tls.server_name`), направляя такие SNI напрямую в локальный TLS-терминатор до ветки REALITY.
  - В `sub_gen.rs` сохранён явный CDN/Host SNI при использовании origin-сертификатов (`resolve_cert_sni_for_export`), а CDN `host_header`-расширение подписки применяется только к L7 CDN/relay-транспортам и пропускается для REALITY.
  - В `config_gen.rs` и `sub_gen.rs` (URI, JSON, Clash) принудительно очищается Vision `flow` (`xtls-rprx-vision`) на не-TCP транспортах VLESS (`xhttp`, `ws`, `httpupgrade`, `grpc`, `splithttp`, `h2`).
- **81 UI-пресет и 41 backend quick-preset для всех 23 протоколов (`ui_version: 20261206-v59`)**:
  - Расширены пресеты и корректные параметры по умолчанию для **TewfAI** (`REALITY Multi-Carrier`, `REALITY TCP Stealth`, `xHTTP CDN`), VLESS/VMess/Trojan (REALITY, Vision, xHTTP, WS, HTTPUpgrade, gRPC), Hysteria2, TUIC v5, AnyTLS, FPTN, Mieru (TCP/UDP), Snell v5, NaiveProxy, MASQUE (H3), OpenConnect (`globalprotect`/`anyconnect`), TrustTunnel, WDTT-RTP, Shadowsocks 2022 (128/256), ShadowTLS v3, WireGuard и AmneziaWG.
  - В форме входящего подключения добавлен чистый сброс полей транспорта/TLS при смене пресета, автоподстановка домена панели и путей сертификата (`data/cert.pem`, `data/key.pem`), а также loopback-перехват для CDN-транспортов на `:443`.
  - Эндпоинт `/api/generate/ss-key` теперь учитывает `bits`/`method` (16 байт для `2022-blake3-aes-128-gcm`, 32 байта для `256-gcm` / `chacha20-poly1305`).
  - Обновлены каталоги протоколов и балансировщиков в Setup Wizard, Cluster и Cascade (`per_country`), а также читаемые метки экспортов подписок.

## v0.5.3 (2026-12-07)

### Интеграция новых возможностей `tachyon-core` и мониторинг
- **Dry-run план применения конфигурации (`POST /api/core/reload-plan`, `POST /api/nodes/{id}/core/reload-plan`)**:
  - Перед сохранением и развёртыванием настроек панель запрашивает у ядра план перезагрузки и заранее отображает в интерфейсе, какие секции изменились и применится ли конфигурация без разрыва текущих соединений или потребуется полный перезапуск.
- **Живой WebSocket-мониторинг (`/api/core/ws/traffic`, `/api/core/ws/connections`, `/api/core/ws/logs`, `src/ws_bridge.rs`)**:
  - Графики трафика, таблица активных соединений и потоковый журнал логов переведены на live WebSocket-мост (HTTP/1.1 и RFC 8441 HTTP/2 Extended CONNECT) с автоматическим переподключением и сохранением функции закрытия соединений.
- **Экспорт метрик Prometheus (`GET /api/core/metrics`, `/api/core/metrics/prometheus-config`, `/api/metrics`)**:
  - Добавлены проксирование метрик ядра в формате Prometheus, per-VPS агрегация в кластере и встроенный генератор `prometheus.yml` в UI.
- **Инструмент `probe-tls --format json` (uTLS) в TCP Probe и AI Doctor**:
  - Добавлена проверка TLS-доменов и отпечатков uTLS через `tachyon-core probe-tls --format json` (эндпоинт `/api/core/probe-tls` и инструмент `probe_tls` в AI Doctor).
- **Генерация share-ссылок узла из ядра (`GET /api/core/proxies/link`)**:
  - Получение актуальных URI-ссылок узлов напрямую из ядра через `/proxies/{name}/link`.

### Протоколы, безопасность и маршрутизация
- **Двусторонняя аутентификация `mTLS` (`client_certificate*`, `client_key*`, `client_authentication`, `client_certificate_public_key_sha256`)**:
  - Добавлены настройка клиентских сертификатов, приватных ключей и проверки SPKI-отпечатков для инбаундов, аутбаундов и межузловых мостов кластера.
- **Слой поверх автоконфига (`--overlay`) и встроенные списки (`rule_set` `type: "inline"`)**:
  - Добавлен редактор и валидатор пользовательского overlay-слоя (`/api/core/overlay*`) с пробросом `--overlay` в команды `check`/`run` и ограничением доступа для `ReadOnly` API-ключей, а также поддержка `inline`-наборов правил.
- **Маршрутизация и OpenConnect `GlobalProtect`**:
  - Добавлена поддержка профиля `globalprotect` для OpenConnect (включая подписки и межузловую маршрутизацию) и полей `override_address` / `override_port` в правилах маршрутизации.
- **Очистка неактуальных заготовок протоколов**:
  - Удалены устаревшие заглушки `hysteria` (v1), `cloudflared`, `sudoku`, `ssh` outbound и `dns` outbound в генераторе конфига, UI, подписках и валидаторах при полном сохранении мастера SSH-кластера и Cloudflare DNS.

## v0.5.2 (2026-12-06)

### Единая конфигурация и миграция
- **Единый файл `tachyon-ui.yaml` (`schema: tachyon/v1`)** (`src/yaml_codec.rs`, `src/store.rs`, `src/core_mgr.rs`, `src/ctl.rs`, `src/node_backup.rs`, `install.sh`):
  - Настройки панели, инбаунды, подписки, правила маршрутизации, кластер и конфиг движка `tachyon-core` объединены в едином читаемом файле `tachyon-ui.yaml` с сохранением пользовательских комментариев и расширенных ключей.
  - Реализована чистая автомиграция существующих инсталляций из `tachyon-ui.json` с сохранением резервной копии в `<data_dir>/backup-pre-yaml/`.

### Подписки, каскадирование и фаервол
- **Персональный выбор внешних подписок/нод (`src/store.rs`, `src/sub_gen.rs`, `src/api.rs`, `src/openapi.rs`, `src/ui.html`)**:
  - В редактор подписки и API добавлены поля `remote_nodes_explicit` и `remote_node_ids`, позволяющие индивидуально включать и выключать внешние серверы и каскады для каждого пользователя.
- **Надёжность каскадов и файрвола (`src/api.rs`, `src/sub_gen.rs`, `src/core_mgr.rs`)**:
  - При пересборке каскадов (`apply_cascade_to_store`) сохраняются ранее добавленные клиенты; отключение `cascade_enabled: false` полностью очищает связанные каскадные инбаунды и аубаунды.
  - Нормализован разбор query-параметров при импорте внешних узлов и добавлено автоматическое `insecure: true` при использовании IP в качестве SNI.
  - Синхронизация правил UFW (`collapse_firewall_port_ranges`) сжимает смежные порты в компактные диапазоны.

### Стабилизация `Unified 443 Front`, `HTTP/2 (h2)` и стартового стека
- **Пул `h2c`-соединений и маршрутизация `HTTP/2` (`src/unified_front.rs`)**:
  - В `UnifiedFrontRouter` добавлен потокобезопасный пул переиспользуемых `h2c`-подключений (`h2c_pool`) для стабильной работы последовательных и параллельных потоков `HTTP/2` (`h2`), `gRPC` и `XHTTP` с автоматическим сбросом при смене таблицы маршрутов.
  - Для `L7Transport::Http` (`h2`) исправлен fallback на HTTP/1.1 (`proxy_http1_streaming`) и приведено к точному совпадению пути (в соответствие с `tachyon-core`); добавлена проверка `tls.mode=none` и диагностические предупреждения о локальном TLS или корневом пути `/`.
  - Явные SNI `Naive`-маршрутов теперь однозначно направляются на `LocalTls`.
- **Уникальные ключи REALITY и порядок настроек в мастерах (`src/store.rs`, `src/api.rs`, `src/setup_wizard.rs`)**:
  - В `PanelStoreData::default()` каждый стартовый REALITY-инбаунд теперь получает собственный ключевой набор (`reality_private_key`, `reality_public_key`, `reality_short_ids`), а при переходе существующего хранилища на `unified_443_native` (`shared_sni`) пересекающиеся `short_id` автоматически разводятся.
  - В Универсальном Мастере параметры сайта и профиль домена применяются до создания стартовых инбаундов (предотвращает захват порта `:443` при выборе `native_80_443`), а `/api/domain/apply-profile` явно предупреждает о конфликтах `443/tcp`.

### Кластер `Master ↔ Child` и сквозной Dual-Stack IPv6 (`::`)
- **Корректная генерация URL и токенов (`src/ui.html`, `src/setup_wizard.rs`, `src/api.rs`, `ui_version`: `20261206-v56`)**:
  - Мастер кластера и Универсальный Мастер теперь включают `web_base_path` в выдаваемые ссылки панели (`selfUrl`, `bulk_import_line`, `master_panel_url`), устраняя отказы подключения дочерних серверов со скрытым путём и сайтом-прикрытием.
  - Исправлено распознавание plain HTTP (`web_tls_mode`: `"http"` / `"plain"` / `"none"`) в `resolve_local_origin_url`.
  - Добавлена автогенерация `node_api_token` при включении ролей `child` / `master` через Настройки (`PUT /api/settings`) и First-Run Wizard (`POST /api/setup/complete`).
- **Dual-Stack IPv6 (`::`) в профилях сайта и настройках (`src/api.rs`, `src/setup_wizard.rs`)**:
  - При `listen_addr = "::"` или IPv6 `public_host` профили `unified_443_native` и `native_80_443` автоматически биндят `:443` на `"::"` вместо `"0.0.0.0"`, а переключение `listen_addr` на `"::"` в `PUT /api/settings` автоматически обновляет `web_https_bind_addr`.

### Прочее
- **Каталог `Tachyon DNS` (`src/smart_dns.rs`)**: добавлены размеры пакетов `.trs` и `.srs` (`size_trs`, `size_srs`) в ответ API каталога списков.

## v0.5.1 (2026-12-05)

### Исправления безопасности и межсетевого экрана
- **Очистка осиротевших правил UFW (`src/core_mgr.rs`, `install.sh`, `Dushnilin/tachyon-ui#1`)**:
  - При синхронизации управляемых правил `ufw` удаляются устаревшие правила с комментарием `# tachyon-ui`, даже если вход отключён или порт более не используется, включая прежний диапазон `10808:10810/tcp`/`udp` (`mixed`/`socks`/`http`) от старых установок.
  - В `install.sh` при обновлении пакета дополнительно очищаются устаревшие правила `ufw` для `10808:10810`.

### Интерфейс и темы оформления
- **Палитра темы `Material Light` (`src/ui.html`, `ui_version`: `20261205-v54`)**:
  - Обновлена палитра светлой темы `Material Light` (`#f5efe9` фон, `#fffcf9` поверхности, `#bf4b28` акцент) с подтверждённым контрастом WCAG 2.1 AA, чтобы она чётко отличалась от `Apple Light`.

## v0.5.0 (2026-12-03)

### Универсальный Мастер настройки, сайт-прикрытие и динамические балансировщики
- **Универсальный Мастер настройки (`src/setup_wizard.rs`, `src/sub_gen.rs`, `src/api.rs`, `src/cluster.rs`, `src/ssh_provision.rs`, `src/ui.html`)**:
  - 6-шаговый мастер (`#modal-unified-setup-wizard`) с точками входа на дашборде, в Command Palette (`Ctrl+K`), в разделах **Ноды**, **Настройки** и на первом шаге мастера кластера; поддерживаются все три режима панели: `Standalone`, `Master + Fleet (1..50 нод)` и `Child`.
  - Смешанный онбординг парка нод (`SSH` на чистый VPS через `--init-child` с поддержкой `TACHYON_ADMIN_USER` + `existing_panel` по URL и Cluster API Token), массовый импорт списком (`Bulk Paste`), общие параметры с поузловым переопределением протоколов/WARP, параллельная раскатка (`Semaphore(3)`) и точечный перезапуск только упавших узлов (`retry-failed`).
  - Встроенный этап настройки **Домена, SSL и Сайта-прикрытия (`SiteDomainSetupSpec`)** с профилями `Unified 443 Front` (`unified_443_native`, `reality_self_steal_443`, `dedicated_https`, `nginx_stream_split`), шаблонами сайта, `web_base_path`, `sub_path`, `covert_knock`, `HSTS` и автопробросом настроек на дочерние ноды; явный контроль требований протоколов к сайту (`ProtocolRequirementInfo`: `naive_https` требует домен + сайт, `tewfai*`/`hysteria2*`/`tuic`/`anytls` рекомендуют домен, `vless_reality`/`amneziawg`/`wireguard` работают без домена).
  - Расширенные пресеты протоколов (`amneziawg` со случайными `H1..H4`, `MTU 1280` и Port Hopping, `wireguard`, `naive_https`, `hysteria2_salamander`), автоподбор WARP и серверные маршруты AI → WARP.
  - Динамические селекторы балансировщиков `@all`, `@country:<CC>`, `@proto:<family>`, `@node:<id>` и явные правила `direct`/`block`/balancer-tag для JSON (`tachyon`/`sing-box`/`openwrt`) и Clash YAML, плюс автоматическая генерация сервисных правил (`svc-ai`, `svc-youtube`, `svc-streaming`, `svc-social`, `svc-gaming`, `svc-dev`, `svc-telegram`, `ru_direct`, custom).
  - Dry-Run предпросмотр и **итоговое хранилище доступов (`SetupSummaryReport`)**: URL панели (с `web_base_path`), Decoy URL, логины/пароли, Cluster API токены, поднятые протоколы/порты, ссылка подписки + QR-код, строка Bulk Import для `Child`-нод и экспорт в `.TXT`/`.JSON` (секреты хранятся только в RAM с 30-минутным TTL и ручной кнопкой сброса `/api/setup-wizard/clear-secrets`).
- **RBAC и OpenAPI (`src/rbac.rs`, `src/openapi.rs`)**: маршруты `/api/setup-wizard/*` описаны в OpenAPI 3.1.0 и закрыты от `ReadOnly` API-ключей.

### Нативный `Telegram MTProxy (Fake-TLS)`, исправления балансировщиков подписок и UI
- **Нативный `Telegram MTProxy (Fake-TLS)` (`src/store.rs`, `src/config_gen.rs`, `src/sub_gen.rs`, `src/ui.html`, `tachyon-core 0.7.0-rc.5+`)**:
  - В инбаунде `mtproto` добавлен режим **`Telegram MTProxy (Fake-TLS — для приложения Telegram)`** (`mode: "telegram"`, `fake_tls: true`, `domain`, опциональный `ad_tag`), с генератором `ee<32hex><domain_hex>` секретов, чистым экспортом ссылок `tg://proxy?server=...&port=...&secret=ee...` и исключением Telegram-only инбаундов из VPN-балансировщиков `sing-box`/`tachyon`.
- **Строгий состав пользовательских балансировщиков (`src/sub_gen.rs`)**:
  - Убрана принудительная подмешка каскадных/удалённых нод (`is_cascade`) в глобальные балансировщики вроде `auto` мимо выбранного списка чекбоксов; теперь для всех балансировщиков с явным `inbound_tags` (включая `auto` и `country-*`) экспортируются строго отмеченные узлы.
  - Автогенерация страновых балансировщиков в `tachyon_json_profile` (для роутеров) теперь срабатывает только тогда, когда у подписки не задано ни одного пользовательского балансировщика (`effective_balancers.is_empty()`); также убрана принудительная достройка `country-*` внутри ветки `proxy` в `client_json_profile`, чтобы на роутере не появлялись 60+ лишних групп при явной настройке своих балансировщиков.
- **Исправление перекрытия списка узлов и панели «Опции» в редакторе балансировщиков (`src/ui.html`, `src/api.rs`, `ui_version`: `20261203-v53`)**:
  - В `.node-grid` внутри `.bal-drawer` добавлена собственная прокрутка (`max-height:220px; overflow-y:auto`) и изоляция контейнера (`overflow:hidden` / `z-index:1` для `.bal-adv-panel`), чтобы большой список узлов (120+) больше не наезжал на панель «Опции».
  - В выпадающий выбор узлов балансировщика добавлен мгновенный текстовый фильтр по имени/стране/протоколу и кнопки **«Все» / «Снять»**.
- **Переименование раздела `SmartDNS` в `Tachyon DNS` (`src/ui.html`, `src/ai_doctor.rs`, `src/api.rs`, `src/smart_dns.rs`, `src/acme_mgr.rs`, документация)**:
  - Все пользовательские названия сервиса, вкладки, мастера настройки, подсказок AI Doctor и HTML-ответов `/dns-bind/` приведены к единому бренду **Tachyon DNS**, чтобы исключить путаницу со сторонним пакетом OpenWrt `smartdns`; маршруты API (`/api/smart-dns*`), хэш `#smartdns` и ключи конфигурации (`smart_dns`) сохранены без изменений для обратной совместимости.

### Масштабное обновление безопасности, автоматизации, аналитики и управления трафиком
- **Защита прокси-входов `mixed` / `socks` / `http` от открытого прокси (`src/default_stack.json`, `src/config_gen.rs`, `src/core_mgr.rs`, `src/api.rs`, `src/ui.html`, `install.sh`)**:
  - Стартовые входы `mixed-in` (`10808`), `socks5-in` (`10809`) и `http-in` (`10810`) по умолчанию привязаны к `127.0.0.1` и отключены (`enabled: false`), а форма добавления инбаунда для `mixed`/`socks`/`http` по умолчанию ставит `127.0.0.1` и выводит предупреждение о безопасности.
  - В генераторе конфига ядра (`src/config_gen.rs`) для `mixed`/`socks`/`http` на любом внешнем (не-loopback) адресе при отсутствии активных клиентов всегда включается fail-closed sentinel-авторизация (`__disabled__` со случайным паролем), исключая появление открытого прокси.
  - Управляемый фаервол (`src/core_mgr.rs`) и установщик `install.sh` больше не открывают порты `mixed`/`socks`/`http`, если у входа нет включённых клиентов, а также фильтруют выключенные и `127.0.0.1`/`::1` инбаунды.
- **TOTP 2FA, белый список IP администратора и оповещения о входе с нового IP (`src/totp.rs`, `src/ctl.rs`, `src/rbac.rs`)**:
  - Двухфакторная аутентификация RFC 6238 (SHA-1, Base32) с генерацией QR-кода, 8 одноразовыми кодами восстановления (`XXXX-XXXX`), проверкой на экране входа и возможностью сброса для операторов владельцем панели.
  - Белый список IP/CIDR для доступа к панели (`admin_ip_allowlist`) и уведомления в Telegram / Webhooks при входе администратора с нового IP.
  - Аварийный сброс из консоли: `tachyon-ui ctl reset-2fa [--user <u>] [--clear-ip-allowlist]`.
- **Облачные бэкапы S3 / R2 и WebDAV (`src/cloud_backup.rs`)**:
  - Прямая выгрузка резервных копий в S3-совместимые хранилища (AWS SigV4) и WebDAV без внешних зависимостей, опциональное шифрование `.tybk`, авторотация последних копий (`keep_remote_last`), фоновый планировщик, тестирование подключения и ручная выгрузка.
- **Динамические группы доступа `Squads` и правила выдачи подписок `SRR` (`src/squads.rs`)**:
  - Группы доступа (`AccessGroupRecord`) с привязкой к локальным инбаундам и управляемым Child-нодам, приоритетами, групповыми ограничениями скорости (`speed_limit_mbps`) и идемпотентной автосинхронизацией клиентов.
  - Правила выдачи подписок (`SubResponseRule`) с фильтрацией по ОС клиента, `User-Agent`, исключению протоколов/транспортов, выбору стран (`only_countries`) и автоматической адаптацией протоколов под сторонние клиенты (`auto_filter_client_protocols`).
  - Опциональные информационные псевдо-ноды квоты трафика и срока действия в выдаваемых подписках (автоматически пропускаются при кластерной синхронизации).
- **Учёт стоимости VPS, Host Bandwidth Guard, множители трафика и Soft `FUP` (`src/traffic_analytics.rs`)**:
  - Биллинг локального VPS и Child-нод (`NodeBillingConfig`: провайдер, стоимость, валюта, дата и цикл оплаты с автопродлением) и сводка ежемесячных расходов по валютам.
  - Защита месячного лимита трафика хостера (`Host Bandwidth Guard`): предупреждение на `80%` и автоматическая пауза ноды на `95%` с исключением из выдачи и синхронизации до сброса нового расчётного цикла.
  - Персональные множители учёта трафика (`traffic_multiplier`) на инбаундах и нодах, ограничение скорости подписки (`speed_limit_mbps`), мягкий режим `Fair Usage Policy` (`FUP`: снижение скорости вместо жёсткого отключения) и календарный сброс трафика по расчётному дню (`billing_day`) с очередью отложенного сброса `PendingNodeReset` для оффлайн-нод.
- **Исходящие Event Webhooks с HMAC-подписью (`src/webhooks.rs`)**:
  - Асинхронный диспетчер событий (форматы `json`, `discord`, `telegram`) с 3 попытками доставки, заголовком `X-Tachyon-Signature: sha256=...`, журналом доставок `/api/webhooks/deliveries` и встроенной защитой от SSRF.
- **Встроенная Time-Series аналитика RRD (`src/traffic_analytics.rs`)**:
  - Компактное кольцевое хранилище `traffic_timeseries.json` (`168` часов + `90` дней + топ-500 подписок за сутки) и SVG-графики трафика (`24h | 7d | 30d | 90d`) на главном экране панели.
- **1-Click Cloudflare WARP / WARP+ Manager (`src/warp_mgr.rs`)**:
  - Автоматическая регистрация и ручной ввод профилей WireGuard (с декодированием `reserved` и поддержкой ключа WARP+), пресеты маршрутизации (`ai`, `google`, `streaming`, `all`) и ротация Anycast-эндпоинтов.
- **Стабильность Windows и OpenAPI**: добавлена спецификация новых маршрутов в `src/openapi.rs`, настроен 8 МБ резерв стека для Windows-сборки, обновлён интерфейс `src/ui.html`.

### Документация и актуальные скриншоты (`v0.5.0`)
- Обновлены и пересняты (`1440×900`, `RU` + `EN`) ключевые экраны интерфейса и добавлены 22 новых скриншота для Универсального Мастера (Шаги 0–5 и Dry-Run), `Squads`, `SRR`, `1-Click Cloudflare WARP`, `TOTP 2FA / Admin IP Allowlist`, `RRD-аналитики / VPS Billing` и нативного `MTProto Fake-TLS`; актуализированы руководства `00`, `04`, `06`, `07`, `11`, `12`, `15-mtproto` и `README`.

## v0.4.24 (2026-12-02)

### Общий SNI на порту 443, HTTP/2 и публичный IP на дашборде
- **Единый порт 443 и общий SNI во встроенном `Unified 443 Front`**:
  - Добавлен режим совместной работы публичного сайта, нескольких REALITY-входов, HTTP-транспортов (`WS`, `HTTPUpgrade`, `gRPC`, `XHTTP`, `HTTP/2`), Naive HTTPS и Tewfai (TCP + `443/UDP`) на одном внешнем IP, порту `443` и общем доменном имени (`shared_sni`).
  - Реализована поддержка туннеля HTTP/2 `CONNECT` для Naive HTTPS и корректная работа `HTTP/2` (`h2`) / `XHTTP` через встроенный `Unified 443 Front`, включая исправление экспорта клиентских ссылок и автоматического выбора внешнего домена на Child-нодах.
  - Добавлена автоматическая проверка конфликтующих и неоднозначных настроек входов при создании и сохранении профилей на общем порту `443`.
- **Публичный IPv4/IPv6 сервера на дашборде**:
  - На главную страницу панели добавлено отображение внешних IPv4 и IPv6 адресов сервера (определяемых на стороне сервера с фоновым кэшированием), кнопками быстрого копирования и поддержкой режима маскировки чувствительных данных.

## v0.4.23 (2026-12-02)

### Исправления IPv6, автосинхронизация кластера и документация
- **Сквозной Dual-Stack IPv6 (`src/store.rs`, `src/sub_gen.rs`, `src/config_gen.rs`, `src/ui.html`, `install.sh`):**
  - Исправлен `host_has_port` и добавлен `wrap_ipv6_host` в `resolve_subscription_url`: голые IPv6-адреса в `public_host`/`tls_domain`/`web_domain` теперь корректно оборачиваются в `[...]` с сохранением порта (`https://[2001:db8::1]:2053/sub/<id>`), а не обрезаются как `host:port`. Аналогично исправлен `getSubPublicOrigin` в `src/ui.html`.
  - При установке с IPv6-адресом (`apply_cli_reset_creds` и `apply_cli_init_child`) `settings.listen_addr` автоматически переводится на `"::"` (dual-stack), чтобы панель и `/sub/<id>` принимали как IPv4, так и IPv6.
  - В `resolve_host` и `apply_external_front_for_export` (`src/sub_gen.rs`) адреса `"[::]"`, `"::1"` и `"[::1]"` добавлены к фильтруемым wildcard/loopback значениям; в `config_gen.rs` `"[::]"` нормализуется в `"::"`.
  - В `install.sh` и `tachyon-panel url` добавлены fallback-проверка `http://[::1]:$PANEL_PORT`, fallback `curl -6` на `api64.ipify.org` и оборачивание IPv6 в `[...]`.
- **Мгновенная автосинхронизация клиентов на управляемые Child-ноды (`src/api.rs`, `src/ssh_provision.rs`):**
  - Добавлен общий синхронизатор `sync_single_managed_node_and_refresh_cache`: клиенты подписок `Master` и кэш `cached_remote_inbounds` теперь пушатся на `Child` без ожидания 60-секундного тикера сразу после добавления/сохранения онлайн-ноды (`POST`/`PUT /api/nodes`), после завершения SSH-провижининга и сразу после создания/обновления инбаунда на Child через прокси (`/api/nodes/:id/proxy/inbounds*`). Если нода в момент добавления недоступна, сразу выставляется `pending_sync = true`.
- **Актуализация руководств и `README` (`ui_version`: `20261202-v47`):**
  - Обновлены гайды [`docs/ru/07-full-setup-and-cluster-guide.md`](docs/ru/07-full-setup-and-cluster-guide.md), [`docs/en/07-full-setup-and-cluster-guide.md`](docs/en/07-full-setup-and-cluster-guide.md), [`docs/ru/00-complete-guide.md`](docs/ru/00-complete-guide.md), [`docs/en/00-complete-guide.md`](docs/en/00-complete-guide.md), `README.ru.md` и `README.md` под `v0.4.23` + `tachyon-core 0.7.0-rc.1`, включая пошаговый чеклист диагностики пустых подписок и IPv6.

## v0.4.22 (2026-12-02)

### Улучшения и исправления
- **Сквозная работа настроек и изоляции доменов (`src/api.rs`, `src/domains.rs`, `src/sub_gen.rs`, `src/unified_front.rs`):**
  - Исправлено сохранение `decoy_upstream` и `ui_lang` в `PUT /api/settings`; в `Unified 443 Front` реализовано реальное HTTP reverse-proxy перенаправление несовпадающих запросов на `decoy_upstream` с безопасным fallback.
  - Закрыта HTTP-изоляция доменов `DomainRole::SubOnly` в `dispatch`: админские маршруты (`/`, `/login`, `/api/*`, `/redeem`) на таком домене принудительно блокируются (`404`), доступны только ACME-проверки и публичные маршруты подписок.
  - Флаг `ech` / `ech_enabled` и параметры раздельного транспорта `xHTTP` (`xhttp_download_*`) проброшены сквозь `domains.rs` в клиентские подписки (URI `ech=1` / `extra=` и JSON `tls.ech` / `transport.downloadSettings`).
- **Производительность и надёжность ядра (`src/core_mgr.rs`, `src/config_gen.rs`, `src/store.rs`):**
  - В `apply_or_reload` добавлена проверка SHA-256 итогового `config.json` (пропуск лишней перезагрузки при неизменном конфиге) и предварительная валидация `tachyon-core check` во временном файле перед остановкой/перезапуском рабочего ядра.
  - В фоновом цикле `core_mgr` добавлен периодический пересчёт трафика операторов (раз в 60с) с автоотключением подписок при превышении `traffic_limit_bytes`; интервал фонового сброса счётчиков на диск увеличен с `30s` до `180s`, а для крупных конфигураций (`>40` инбаундов или `>100` подписок) включена компактная JSON-сериализация.
  - Убран повторный спам в логах о невалидном outbound-ключе `masque` (логируется один раз за запуск процесса).
- **Удобство эксплуатации и UI (`src/ctl.rs`, `install.sh`, `src/sub_bulk.rs`, `src/ui.html`, `ui_version`: `20261202-v46`):**
  - Команды `ctl reset-pass` и `ctl restore` автоматически останавливают/запускают активную службу `tachyon-ui` во избежание перезаписи конфигурации демоном; в `tachyon-panel` (`install.sh`) добавлена передача `ctl`, `url`, `operators`, `menu`.
  - В `AppState::load_or_create` добавлена автомиграция `setup_completed = true` для уже настроенных панелей.
  - В `sub_bulk` и `#modal-sub-bulk-create` добавлен выбор конкретных целевых инбаундов и лимит `MAX_BULK_CLIENT_ENTRIES = 10 000`; в таблицах подписок и инбаундов добавлена пагинация (`50 / 100 / Все`), в разделе нод — кнопка «Досинхронизировать», и расширен словарь `RU / EN` до 231 ключа.

## v0.4.21 (2026-12-02)

### Новые возможности
- **Роли и квоты операторов (RBAC) и Scoped API-ключи (`src/rbac.rs`, `src/api.rs`, `src/store.rs`, `src/ui.html`):**
  - Добавлены роли `owner`, `operator` и `reseller` с квотами `max_users`, `max_active_users`, лимитом/периодом сброса трафика, запретом эскалации ролей и изоляцией подписок реселлеров.
  - Добавлены долгоживущие API-ключи `tyk_*` со скоупами `read_only`, `billing` и `admin` (через `Authorization: Bearer` или `X-API-Key`, хранение только SHA-256 хеша), эндпоинт `GET /api/me` и спецификация OpenAPI 3.1.0 на `GET /api/openapi.json` (`src/openapi.rs`).
- **Реестр ролей доменов и пул CDN IP (`src/domains.rs`, `src/sub_gen.rs`, `src/unified_front.rs`, `src/ui.html`):**
  - Выделены роли `direct`, `cdn`, `cdn_ip_pool`, `worker`, `relay` и `sub_only`: домены `sub_only` строго изолируются от экспорта прокси-нод, приоритезируются для ссылок подписок и всегда маршрутизируются на локальный TLS-фронт панели (`SniDecision::LocalTls`); `cdn_ip_pool` разворачивает пул IP с сохранением `SNI`/`Host`, а `POST /api/domains/:id/probe-cdn` замеряет TCP-задержку пула. Добавлена настройка `decoy_upstream` для несовпадающих запросов фронта.
- **Серверная CLI-утилита `tachyon-ui ctl` (`src/ctl.rs`, `src/main.rs`):**
  - Реализованы подкоманды `ctl status`, `ctl url`, `ctl reset-pass`, `ctl backup`, `ctl restore`, `ctl operators` и интерактивное консольное меню `ctl menu`.
- **Пакетное управление и миграционный импорт подписок (`src/sub_bulk.rs`, `src/api.rs`, `src/ui.html`):**
  - Добавлены `POST /api/subs/bulk-create` (`1..=1000` подписок + выгрузка CSV), `POST /api/subs/bulk-action` (`extend`, `reset_traffic`, `toggle`, `add_tag`, `remove_tag`, `assign_nodes`, `delete`), фильтр `Истекают ≤7д`, фильтрация по тегам и импортёр `POST /api/subs/import` (CSV / JSON с режимом `dry_run` и сохранением исходных `uuid` и `sub_id`).
- **Роутер форматов подписок, WireGuard `.conf` и предпросмотр (`src/sub_gen.rs`, `src/api.rs`, `src/ui.html`):**
  - Поддержаны явные суффиксы `/sub/<id>/{auto,clash,singbox,wg,wireguard,raw,openwrt}`, автовыбор формата по `User-Agent`, экспорт `.conf` для WireGuard/AmneziaWG (с параметрами `Jc`/`Jmin`/`Jmax`/`S1`/`S2`/`H1..H4`), админский предпросмотр `GET /api/subs/:sub_id/preview` и переключение языка `RU | EN` в панели и на портале подписки (`?lang=ru|en`).
- **Offline-First дельта-синхронизация кластера (`src/cluster.rs`, `src/api.rs`, `src/ui.html`):**
  - Внедрён монотонный курсор `last_sync_seq`, учёт накопленных дельт `pending_delta_count`, метка `offline_since`, редактированное поле `last_sync_error` и сводка здоровья узлов `GET /api/nodes/health`.
- **Мастер первого запуска, URI-инспектор и инструменты конфигурации (`src/config_gen.rs`, `src/api.rs`, `src/ui.html`):**
  - Добавлены 3-шаговый мастер первого запуска (`POST /api/setup/complete`), локальный браузерный инспектор/редактор URI, структурный diff конфигурации ядра (`POST /api/core/config/preview`), откат настроек инбаунда к эталону (`POST /api/inbounds/:id/reset-preset`) и поля раздельного транспорта `xHTTP` (`downloadSettings`).
- **Безопасность, наблюдаемость и сеть (`src/crypto_gen.rs`, `src/node_backup.rs`, `src/audit_log.rs`, `src/api.rs`):**
  - Внедрены PBKDF2-HMAC-SHA256 для паролей, права `0600` через `write_atomic_private`, шифрованные резервные копии `TYBK1`, журнал аудита `AuditLog` (`/api/audit-log`), независимый rate-limit на `/api/login`, скрытый `/metrics` с Bearer-токеном и HTTP/1.1 Keep-Alive (до 128 запросов на соединение).

### Исправления и оптимизация
- **Производительность веб-интерфейса (`src/ui.html`, `ui_version`: `20261202-v45`):** удалены ресурсоёмкие эффекты `backdrop-filter`, скрытые модальные окна переведены на `display: none` до `.open`, оптимизирована перерисовка графиков `Chart.draw()`, отключён постоянный `MutationObserver` при выключенной маске приватности и исправлен маршрут `GET /api/routes` при настройке `Telegram WebSocket (KWS)`.
- **Сквозной IPv6 Dual-Stack и SSH-провижининг дочерних нод (`src/store.rs`, `src/config_gen.rs`, `src/ssh_provision.rs`, `install.sh`):** автоматический перевод wildcard-прослушивания инбаундов в `::` на IPv6-хостах, настройка `net.ipv6.bindv6only = 0`, единый транспорт авторизации для `ssh` и `scp` и загрузка staged-бинарника `tachyon-core` по SSH.

## v0.4.20 (2026-12-02)

### Новые возможности
- **Встроенный `Unified 443 Front` без внешнего NGINX (`unified_443_native`):** реализован встроенный фронтенд на порту `:443`, объединяющий L4 SNI-мультиплексор (прозрачный passthrough в локальные REALITY-инбаунды без терминации TLS), терминацию TLS с ALPN `h2` + `http/1.1` и hot-reload сертификатов, L7 reverse proxy для транспортов WebSocket, HTTPUpgrade, gRPC (`h2c` с сохранением trailers), XHTTP и HTTP, а также маршрутизацию веб-панели, API, подписок, stealth-путей и Covert Knock.
- **Изолированный loopback masquerade `:18080`:** при активном UDP-инбаунде на `:443` (Hysteria2 или TUIC) панель автоматически поднимает локальный masquerade-обработчик на `127.0.0.1:18080`, который отдаёт исключительно публичную страницу без доступа к панели, API и подпискам.
- **Панель живого статуса маршрутов фронта в UI:** на Шаге 2 мастера настройки добавлен блок отображения активных REALITY SNI-маршрутов, L7-путей, статуса masquerade `:18080` и возможных конфликтов SNI, а на Шаге 3 — индикатор встроенного обслуживания stealth-маршрутов без NGINX.

### Исправления
- **Профиль `REALITY Self-Steal` и доступность подписок по HTTPS:**
  - При применении профиля `reality_self_steal` первичный активный REALITY-инбаунд автоматически переводится на `0.0.0.0:443` с handshake на локальный HTTPS-порт панели (`127.0.0.1:8443`), а при отсутствии активного REALITY-инбаунда или занятом порте `443/tcp` выводится явное предупреждение.
  - Выделенный HTTPS-слушатель (`127.0.0.1:8443`) теперь поддерживает ALPN `h2` и обслуживает HTTP/2-подключения напрямую через панель.
  - Исправлены дефолтные значения карточки `reality_self_steal` в веб-интерфейсе (`HTTP :80`, `HTTPS :8443` на `127.0.0.1`, `TLS: auto`).
- **Ложные конфликты портов в статусе TLS:** UDP-only протоколы (`hysteria2`, `tuic`, `masque`, `wireguard`, `amneziawg`) исключены из проверки конфликтов с TCP-портами панели (`listen_port`, `web_http_port`, `web_https_port`).

## v0.4.19 (2026-12-01)

### Исправления
- **Ссылки подписок и веб-портала за NGINX / Unified 443 Front:** устранена генерация ссылок вида `http://<домен>:2053/...` при настроенном HTTPS-фронте `Unified 443 Front` или `Reverse Proxy` (включая старые конфигурации с сохранённым HTTP-режимом, веб-портал подписки, Telegram-бота и клиентский предпросмотр URL); добавлен учёт заголовка `X-Forwarded-Proto: https` от локального доверенного прокси.
- **Автосохранение управляемого NGINX при «Применить в NGINX»:** после успешного применения конфигурации NGINX панель автоматически включает режим автообновления NGINX и переводит устаревший HTTP-режим фронтенда в совместимый режим, чтобы последующие правки маршрутов подписок и входящих автоматически обновляли конфигурацию NGINX.
- **Понятная работа с ролью ноды `relay` в подписках без входящих Мастера:** в редакторе подписки дочерние ноды в роли `relay` больше не отмечаются как прямые узлы выдачи (отображаются с пометкой `relay · только каскад`), перед сохранением подписки с нулём экспортируемых узлов выводится предупреждение о будущем ответе `404`, а в таблице подписок и мастере кластера добавлены явные подсказки по выбору роли `direct` / `hybrid`.

## v0.4.18 (2026-12-01)

### Исправления
- **Применение конфигурации NGINX на чистом Ubuntu 24.04 и при неактивном сервисе:** устранена причина отката конфигурации при нажатии «Применить в NGINX» на серверах со свежими пакетами `nginx.org` mainline и на системах с остановленным процессом или пустым PID-файлом; установщик предварительно готовит каталоги кеша с нужным системным пользователем.
- **Связка «Изоляция пути панели → Настройка домена → Применение в NGINX»:** переключение на профили `Unified 443 Front` и `Reverse Proxy`, а также применение конфигурации NGINX больше не обрывает текущую HTTPS-сессию веб-панели и сохраняет корректные HTTPS-ссылки для подписок.
- **Смена пути панели и путь к конфигурации NGINX:** кнопка применения нового пути панели учитывает введённый или сгенерированный в поле путь и дожидается обновления управляемого NGINX до перехода браузера на новый адрес; указанный в интерфейсе нестандартный путь к `nginx.conf` передаётся при проверке и применении.

## v0.4.17 (2026-12-01)

### Исправления
- **Подписки только с дочерними нодами (без локальных входящих Master):** устранена проблема, из-за которой подписка без выбранных входящих на Master-сервере (включая сценарий снятия всех входящих Master, удаления всех входящих Master или использования Master исключительно как агрегатора/управляющей панели для управляемых дочерних нод) теряла учётные данные клиента, выпадала при синхронизации кластера, отдавала пустую выдачу или не открывала веб-страницу подписки (в том числе в stealth-режиме).
  - Учётные данные клиента подписки (имя, UUID, пароль, статус активности, лимит трафика, срок действия) сохраняются независимо от наличия локальных входящих Master и автоматически восстанавливаются при загрузке конфигурации.
  - Синхронизация кластера с управляемыми нодами продолжает доставлять и обновлять клиентов таких подписок без удаления.
  - Генерация подписок (включая профили Clash Meta и HTML-страницу подписки) корректно формирует узлы управляемых дочерних серверов и открывает карточку подписки при нулевом числе локальных входящих Master.
  - Операции сохранения, переключения активности, продления, массовых действий, переименования подписки, удаления входящих Master и выдачи через Telegram-бота полностью поддерживают подписки без локальных входящих Master.
  - Веб-интерфейс корректно отображает клиентов и параметры таких подписок в таблице и редакторе.

## v0.4.16 (2026-12-01)

### Исправления

- **Stealth-маршруты подписок и Covert Knock за внешним NGINX (`src/acme_mgr.rs`, `src/api.rs`, `src/ui.html`, `ui_version`: `20261201-v35`)**:
  - Генераторы NGINX для `reverse_proxy` и `unified_443_front` теперь используют `location ^~ {sub_prefix}` (защита от перехвата regex-правилами вроде `\.json$`), автоматически добавляют `location ^~ /sub/` при `sub_legacy_alias == true` и явный `location = {covert_knock_path}` (по умолчанию `/assets/manifest.json`) при `covert_knock_enabled == true` с передачей `If-None-Match` и `X-Client-Digest`.
  - Добавлен готовый подключаемый drop-in сниппет `stealth_snippet` (`# /etc/nginx/snippets/tachyon-stealth.conf`), возвращаемый в `GET /api/domain/proxy-snippet` (`nginx_stealth_snippet`) и доступный во вкладке **«Stealth-сниппет (свой vhost)»** в UI с копированием и скачиванием `tachyon-stealth.conf`.
  - В изолированном UDP masquerade блоке `:18080` и в Caddy `@blocked` при `covert_knock_enabled` дополнительно закрывается `covert_knock_path` (404).
  - В `PUT /api/settings` и на Шагах 3–4 Мастера маскировки при активном внешнем NGINX (`nginx_managed == false`) добавлены явные предупреждения о необходимости применить обновлённый сниппет NGINX после смены `sub_path_style` / `sub_path` / `covert_knock_path`.

### Проверки

- `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings` (0 предупреждений).
- `cargo test`: `181 passed; 0 failed; 1 ignored`.
- `node --check` по JS в `src/ui.html`: успешно (`node --check OK`).

## v0.4.15 (2026-12-01)

### Новые возможности и исправления

- **Сквозное исправление MTProto (`mtproto` / `mtproxy`) и Telegram WebSocket (`telegram-ws` / `kws`) (`src/store.rs`, `src/config_gen.rs`, `src/sub_gen.rs`, `src/api.rs`, `src/ui.html`)**:
  - **Согласование с контрактом `tachyon-core` (инбаунд)**: `mtproto`-инбаунд в `sanitize_inbound_for_protocol`, экспорте подписок (`tg://proxy` и клиентский JSON) и UI теперь очищается от неподдерживаемых серверным инбаундом `telegram-ws`/`kws`, `tls` и FakeTLS `ee...`, нормализует секрет к строгому 32-hex формату и предлагает поддерживаемые режимы туннеля `Standard (mtproto)` и `Fast (mtproxy)`.
  - **Поддержка всех режимов на аутбаунде `mtproto`**: в `build_outbound_record_json` нормализуются режимы `mtproto`, `mtproxy`, `telegram-ws` и `kws`, отфильтровываются лишние поля по белому списку (`MTPROTO_OUT_FIELDS` + диал-опции), очищаются пустые `server`, `server_port: 0` и пустой `secret`, автоматически включается `tls: { "enabled": true }` для WebSocket KWS.
  - **Настройка `Telegram WebSocket (KWS)` в 1 клик**: добавлен идемпотентный эндпоинт `POST /api/core/telegram-ws-setup` и кнопки быстрого запуска (`setupTelegramWsOutbound`) на Дашборде, в разделе **Исходящие** и в Command Palette (`Ctrl+K`), создающие outbound `telegram-ws` и **два раздельных** правила маршрутизации (`ip_cidr` Telegram DC1–DC5 и `domain_suffix` Telegram).
  - **Клиентские профили и импорт подписок**: добавлен тумблер `sub_client_telegram_ws` в Настройки для включения `telegram-ws` и раздельных правил в `client_json_profile` и `tachyon_json_profile`; в `parse_external_node_outbound` добавлен парсинг внешних ссылок `tg://proxy?...` и `mtproto://...` (с пропуском `mtproto` в Clash/Mihomo экспорте).
- **Вёрстка топбара в компактном режиме (`src/ui.html`, `ui_version`: `20261201-v34`)**:
  - В компактной ширине (`1360px`) и на экранах `< 1680px` топбар переведён в 2-строчную компоновку (`flex-wrap: wrap`, `.topbar-nav` во всю ширину второй строки), чтобы все 9 вкладок навигации (включая **Настройки**) всегда оставались видимыми без горизонтального среза; флаги `RU / EN` вынесены в `.tb-flag-xl`.

### Проверки

- `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings` (0 предупреждений).
- `cargo test`: `179 passed; 0 failed; 1 ignored`.
- `node --check` по JS в `src/ui.html`: успешно (`node --check OK`).

## v0.4.14 (2026-12-01)

### Новые возможности

- **Единое управление кластером `Master ↔ Child` (`src/api.rs`, `src/cluster.rs`, `src/ui.html`)**:
  - Постоянный переключатель серверов в шапке (`#topbar-node-switch`) и мобильном меню, кнопка **«Управлять»** (`enterChildPanel`) во вкладке **Ноды**, синий контекст-баннер с быстрым переключением дочерних нод, статусом/рестартом ядра и бейджами `Master` для глобальных вкладок (**Подписки**, **Ноды**, **Бот и Биллинг**).
  - Прозрачный серверный прокси `/api/nodes/:id/proxy/*` для полного управления дочерним узлом (обзор, входящие, исходящие, маршруты, SmartDNS, настройки и диагностика) прямо из единого интерфейса Master.
  - **Автоматическое назначение ролей**: при добавлении или SSH-установке дочернего сервера текущая панель автоматически получает роль `master`, а подключаемый узел — `child`.
- **4-шаговый Мастер кластера и SSH авто-установка (`src/ssh_provision.rs`, `src/main.rs`, `src/api.rs`, `src/ui.html`)**:
  - Мастер подключения (`modal-cluster-wizard`) со сценариями: установка нового сервера по SSH, подключение существующей панели и настройка роли текущей панели.
  - Живой SSH-установщик (`ssh_provision`): загрузка статического ELF-бинарника через `scp`, поддержка пароля (`sshpass`/`SSH_ASKPASS`) и ключа, автонастройка файрвола, передача параметров через CLI `--init-child` и выбор стартового инбаунда через `POST /api/inbounds/quick-preset`.
  - Встроенная проверка связи с удалённой панелью через `POST /api/cluster/probe`.
- **Сквозной IPv6 и TLS-пиннинг (`src/cluster.rs`, `src/ssh_provision.rs`, `src/api.rs`, `install.sh`, `src/ui.html`)**:
  - Полная поддержка IPv6-адресов вида `https://[ipv6]:port` в нодах кластера, SSH-провижининге (`curl -g`), опция `tls_insecure` для самоподписанных сертификатов и SHA-256 пиннинг сертификата (`tls_cert_sha256`), а также `curl -6` fallback и вывод `[ipv6]` в `install.sh`.
- **Packet Strategy Fuzzer и AI Doctor v3.0 (`src/fuzzer.rs`, `src/ai_doctor.rs`, `src/api.rs`, `src/ui.html`)**:
  - **Packet Strategy Fuzzer** (`/api/fuzzer/*`): анализ DPI Stage 0, прогон встроенных и комбинаторных `desync`-стратегий через песочницу ядра с рейтингом и применением лучшей стратегии.
  - **AI Doctor v3.0** (`/api/diagnostics/*`): локальная диагностика 6 подсистем (14 проверок), 1-click исправления с безопасным откатом, встроенная RAG-база знаний и чат с LLM-помощником.
- **Раздельные лимиты подписок HWID и IP (`src/store.rs`, `src/sub_gen.rs`, `src/cluster.rs`, `src/ui.html`)**:
  - Независимое ограничение привязанных устройств по HWID (`device_limit`) и одновременных уникальных IP в `tachyon-core` (`ip_limit` + флаг `ip_limit_explicit`) с синхронизацией на дочерние серверы и раздельным отображением в редакторе и 360°-инспекторе.
- **Правки и полировка UI (`ui_version`: `20261201-v33`)**:
  - Цвета графика скорости на дашборде приведены к легенде (`↓ Download` — зелёный, `↑ Upload` — синий).
  - Исправлена опечатка в подписи «Бессрочно», добавлен глобальный не-блокирующий `toast()`, исправлен выбор страны в Мастере кластера.

### Исправления и стабильность

- **Кластер `Master → Child` и подписки (`src/cluster.rs`, `src/api.rs`, `src/sub_gen.rs`, `src/smart_dns.rs`, `src/ui.html`)**:
  - Восстановлены метрики и авто-включение управляемых узлов (`managed_tachyon_node`) на дашборде (`cascade_summary`: число синхронизированных/здоровых узлов и лучший пинг) и в подписках при `managed_nodes_explicit == false`.
  - В `build_sync_payload_for_subs` объединяются непустые `flow`, лимиты, сроки и WG-поля по всем инбаундам; формируются `delete_sub_ids` как для запрещённых подписок, так и для удалённых оффлайн `synced_from_master` записей из `cached_remote_inbounds`.
  - `poll_managed_nodes_once` защищён от гонки снятия `pending_sync` с помощью счётчика поколений `cluster_sync_gen` и прекращает синхронизацию при ошибке probe.
  - Защита локальных подписок от переключения `synced_from_master = true`, сохранение `device_limit` при частичном обновлении `POST /api/subs`, снятие `synced_from_master` на локально изменённых клиентах и доведённая синхронизация в `/api/subs/{id}/reset-traffic`, `/rotate`, `/rotate-token`, `/apply-profile`, `/batch-action`.
  - В экспорте подписок: учёт `effective_sni` в URI, отказ от отката `match_child_client` при отключённом дочернем клиенте или пустом WG-ключе, декодирование unpadded URL-safe `ss://`, маппинг `shadowsocks` → `ss` и опций `ws`/`grpc`/`httpupgrade`/`obfs` для Clash, нормализация SNI и поддержка pin/self-signed сертификатов для зашифрованного HTTP DNS-транспорта.
- **Безопасность, API, бэкапы и целостность сохранения (`src/api.rs`, `src/store.rs`, `src/node_backup.rs`)**:
  - В `extract_forwarded_client_ip` убрано доверие к подделываемому левому адресу в `X-Forwarded-For` — используется валидный `X-Real-IP` или правый не-доверенный `IpAddr`.
  - Убран обход проверки гранта `external_subs_unlocked` в `/api/cascade` и `/api/cascade/preview` при `mode=tachyon_node`.
  - Валидация зарезервированных путей в `web_base_path`, перевыпуск сессионной cookie с новым `Path` и reload nginx при `randomize-base-path`, строгая проверка `u16` порта в `/api/tools/tcp-probe`, защита от усечения `u64 as u32` в `PUT /api/settings`.
  - Фиксация `backup_last_run_at`, перезагрузка SmartDNS после `/api/backup/restore` и `/api/snapshots/restore`, защита `restore_from_tgz` от переполнения размера tar-заголовка, ожидание фактического поколения записи и проброс ошибок в `save_coalesced`.
- **Генерация конфига, ядро, TLS/ACME, stealth-сайт и UI (`src/config_gen.rs`, `src/core_mgr.rs`, `src/tls_srv.rs`, `src/acme_mgr.rs`, `src/stealth_web.rs`, `src/ui.html`)**:
  - В `build_core_config` вычистка висячих ссылок на outbound'ы выполняется после генерации балансировщиков, отбрасываются висячие `route_rules` и `rule_set.download_detour` (без лишних `http_clients`), выровнен расчёт `smart_dns_bridge_ports`, а встроенные `direct`/`block` материализуются по фактической потребности.
  - В `CoreManager` запись и проверка конфига (`kill_on_drop(true)`) вынесены из-под `proc.lock()`, добавлены `start_lock`/`download_lock`, ожидание поколения перезагрузки и уникальные временные файлы скачивания.
  - В `ListenerSupervisor` и ACME исправлено обрамление IPv6 (`[::]:port`), проверка публичного порта 80 (`is_public_port_bound(80)` без loopback), сохранение прежнего `Primary` до успешного бинда нового, сохранение `last_good_cfg` при ошибке вторичных портов и убрано вечное кэширование открытых портов файрвола.
  - В `stealth_web` исправлены дедупликация пула ротации с сохранением порядка и `clean_host_label` для IPv6; `GET /api/site/preview?mode=rotate` разрешается в активный шаблон.
  - В UI: защита от гонки вкладок диагностики + `rtt_ms`, сохранение фильтра `rule_set` при перерисовке, превью активного шаблона при `site_mode=rotate` и переключатель GeoHide-подмены для зашифрованного HTTP DNS-транспорта (по умолчанию выключен, чтобы не ломать маршрутизацию роутера).

### Документация

- Обновлены 17 файлов двуязычной документации (`README.md`, `README.ru.md`, `CHANGELOG.ru.md`, главы `docs/ru/{00,01,03,05,06,07,11}` и `docs/en/{00,01,03,05,06,07,11}`) с описанием единого управления `Master ↔ Child`, 4-шагового Мастера кластера, `--init-child`, сквозного IPv6, Packet Strategy Fuzzer, AI Doctor v3.0 и раздельных лимитов HWID/IP.
- Сняты и встроены 24 актуальных скриншота интерфейса `v0.4.14` (12 `RU` + 12 `EN`) в `docs/images/{ru,en}/` и `docs/images/ui/{ru,en}/`.

### Проверки

- Форматирование и статический анализ: `cargo fmt --check` (код `0`), `cargo clippy --all-targets -- -D warnings` (0 предупреждений).
- Модульные и интеграционные тесты: `cargo test` — `174 passed; 0 failed; 1 ignored`.
- Интерфейс и документация: `node --check` по JS в `src/ui.html` (`JS OK`), проверка всех 17 `.md` файлов и 24 скриншотов (0 битых ссылок).

## v0.4.13 (2026-11-28)

### Исправления и новые возможности

- **Кластер `Master → Child`: изоляция подписок и роли `relay` (`src/cluster.rs`, `src/store.rs`, `src/api.rs`, `src/ui.html`)**:
  - Для управляемых узлов с ролью `relay` полностью отключена синхронизация пользовательских подписок и клиентских записей (используется только сервисный туннель `cluster-link-*`), а `POST /api/nodes/<id>/sync-clients` корректно пропускает `relay`-узлы и сбрасывает `pending_sync`.
  - Для узлов `direct` и `hybrid` синхронизированные с Master записи помечаются флагом `synced_from_master`: авторизация и лимиты устройств работают, но мастерские подписки и служебные `cluster-link-*` больше не отображаются во вкладке **Подписки** и `GET /api/subs` дочерней панели (доступны по `?include_synced=1`) и не раздаются с её публичного `/sub/<id>`.
- **Rule-sets и совместимость с `tachyon-core` (`src/sub_gen.rs`, `src/config_gen.rs`, `src/store.rs`, `src/ui.html`)**:
  - Заменена отсутствующая ссылка `gemini.trs` на `google_ai.trs` (включая авто-миграцию существующих `tachyon-ui.json` при старте).
  - Устаревшее поле `download_detour` в `route.rule_set` заменено на верхнеуровневый блок `http_clients` (`rs-http-<detour>`) и строковую ссылку `http_client`.
  - В разделе маршрутизации добавлен поиск по таблице `rule_set` для быстрого редактирования и удаления записей.
- **Веб-стек, маскировка и стабильность слушателей (`src/tls_srv.rs`, `src/stealth_web.rs`, `src/api.rs`, `src/ui.html`)**:
  - `ListenerSupervisor` сохраняет активные сокеты с неизменённой конфигурацией (включая `Primary`) без пересоздания с `EADDRINUSE` и откатывается только при потере `Primary`.
  - Шаблоны `status_page` и `/status` обёрнуты в полноценный HTML-макет; добавлены страницы `/api-ref` (`cloud_docs`) и `/incidents` (`status_page`); `GET /api/site/preview` принимает оба параметра `mode=` и `template=`.
  - На порту `:80` запросы `/.well-known/acme-challenge/*` отдают `200`/`404` напрямую без `301`, а HTTP-редирект в `reality_self_steal` и при loopback-привязке всегда ведёт на внешний HTTPS (`:443`), а не на локальный `:8443`.
  - Библиотека встроенных публичных сайтов расширена до 20 шаблонов + режим `rotate` с автоматической ротацией по расписанию (`POST /api/site/rotate`), добавлена кнопка рандомизации `web_base_path` (`POST /api/settings/randomize-base-path`), `GET|POST /api/web/self-audit` дополнен 10-й проверкой (`honeypot_enabled`).
- **Полный бэкап узла `.tar.gz` и ротация (`src/node_backup.rs`, `src/api.rs`, `src/ui.html`)**:
  - Реализована сборка и восстановление полного `.tar.gz` архива узла (конфигурация панели, `data/` без `bin/` и `backups/`, системные юниты/правила) с проверкой путей, расписанием и монотонной ротацией локальных архивов (`GET /api/backup?mode=full`, `GET /api/backup/status`, `POST /api/backup/create`, `GET /api/backup/download`, `DELETE /api/backup/item`, `POST /api/backup/restore`) и карточкой управления в настройках.
- **Операторская диагностика сети (`src/net_diag.rs`, `src/core_mgr.rs`, `src/api.rs`, `src/ui.html`)**:
  - Добавлены инструменты **MTR / Трассировка** (`POST /api/tools/mtr` с жёсткой валидацией хоста), **TCP / TLS Probe** (`POST /api/tools/tcp-probe`, включая массовую проверку инбаундов панели и анализ X.509-сертификатов) и расширенный **Speedtest** (`POST /api/tools/speedtest`: Ping, Jitter, Download 4 МБ, Upload 2 МБ) в 4-вкладочной модалке сетевой диагностики.
- **Горячее применение обновлённых TLS-сертификатов в `tachyon-core` (`src/core_mgr.rs`, `src/acme_mgr.rs`, `src/api.rs`)**:
  - После автоматического продления сертификата ACME, ручного выпуска `POST /api/tls/issue-acme` или генерации самоподписанного сертификата `POST /api/tls/generate-self-signed` панель вызывает `CoreManager::hot_reload_tls_if_running` (перезапись конфига и `PUT /configs` без рестарта процесса ядра), благодаря чему новые подключения к `Hysteria 2` и другим TLS-входам сразу получают свежий сертификат без разрыва существующих сессий `VLESS`/`FPTN`.

## v0.4.12 (2026-11-27)

### Исправления и улучшения

- **Исправление сохранения `desync` Outbound и совместимость с `tachyon-core 0.6.9` (`src/store.rs`, `src/api.rs`, `src/config_gen.rs`, `src/ui.html`)**:
  - Убрана запись несуществующего поля `udp_fake_packets` в форме `desync` и шаблонах; вместо него переключатель **UDP Fake (QUIC Initial)** управляет поддерживаемыми полями ядра `udp_fake`, `quic_desync` и `udp_repeats`.
  - Исправлены встроенные шаблоны `desync` (`Fake + Split`, `Disorder SNI` → `fake_disorder`, `Чистый Split` без невалидных `fooling: "none"` и `fake_ttl: 0`).
  - Добавлена автоматическая миграция и очистка настроек `desync` в `sanitize_outbound_for_type` (при старте `AppState::load_or_create` и сохранении через `POST`/`PUT /api/outbounds`) и whitelist допустимых полей в `config_gen::build_outbound_json` — ранее сломанные `tachyon-ui.json` лечатся автоматически при перезапуске панели.
- **Приоритет вывода ошибки `tachyon-core check` и статический `musl`-артефакт для `linux-amd64` (`src/core_mgr.rs`, `install.sh`)**:
  - При ошибке `tachyon-core check` реальная диагностическая строка (`check: ...`) теперь выводится первой, а предупреждения динамического загрузчика (`libc.so.6: weak version 'GLIBC_2.39'`) — после неё.
  - Для `linux-amd64` (`x86_64`) установщик `install.sh` (`tachyon-panel update-core`) и менеджер обновлений в `src/core_mgr.rs` теперь по умолчанию выбирают статическую сборку `tachyon-core-x86_64-<tag>.tar.gz` (musl) с запасным fallback на `linux-amd64` (glibc), а шаблон `aarch64` строго отсеивает Android/пакетные архивы.

## v0.4.11 (2026-11-27)

### Исправления и улучшения

- **Обновление `TewfAI` под `tachyon-core 0.6.9` (`src/store.rs`, `src/sub_gen.rs`, `src/ui.html`)**:
  - **Пресеты `TewfAI` по умолчанию переведены на `REALITY` (`src/ui.html`)**: для VPS без собственного ACME-домена и `fallback`-сайта первыми пресетами теперь создаются `TewfAI REALITY Multi-Carrier`, `TewfAI REALITY TCP Stealth` и `TewfAI REALITY Video Stream + PQC`, а для режима `TLS` добавлено пояснение и автоподстановка домена панели.
  - **Фикс клиентского `TewfAI + REALITY + QUIC` (`src/sub_gen.rs`)**: при экспорте клиентских подписок для `TewfAI` с `tls.mode == "reality"` и активным носителем `quic` автоматически формируется `quic.tls` (`enabled: true`, `insecure: true`, `alpn: ["h3"]`, `server_name`), чтобы клиент принимал отдельный QUIC HTTP/3 сертификат сервера и не отключал QUIC-носитель.
  - **Полная поддержка `handover.rotate_secs` и `handover.rotate_mb` (`src/store.rs`, `src/sub_gen.rs`, `src/ui.html`)**: добавлены поля в `ProtocolExtras`, санитизацию при сохранении/переключении протокола, в формы `Inbound`/`Outbound`, экспорт JSON и ссылки `tewfai://`.
- **SmartDNS DoH подсказка для роутеров (`src/ui.html`)**:
  - В карточке подключения `SmartDNS v2` и мастере настройки добавлена отдельная строка и кнопка копирования DoH-адреса без префикса `https://` (`domen/dns-query/<token>`) для старых версий клиентов/роутеров.

## v0.4.10 (2026-11-27)

### Исправления и стабильность

- **Совместимость `MTProto` с `tachyon-core 0.6.9` (`src/config_gen.rs`, `src/sub_gen.rs`, `src/store.rs`, `src/api.rs`)**:
  - Все входящие/исходящие профили `mtproto`, экспортированные ссылки/JSON в подписках и узлы из кластера `Master → Child` теперь приводят `secret` к строгому 32-символьному lowercase hex-формату (`normalize_mtproto_secret_32hex`, с автоматическим снятием префиксов `ee`/`dd` и длинного FakeTLS-хвоста), а `transport` — к валидному перечню (`abridged`, `intermediate`, `padded_intermediate`, `full`). Новые `mtproto`-инбаунды сразу создаются с 32-hex секретом.
- **Изоляция параметров по активному протоколу и вкладке (`src/store.rs`, `src/api.rs`, `src/cluster.rs`, `src/ui.html`)**:
  - Добавлена функция `sanitize_inbound_for_protocol`: при сохранении (`POST`/`PUT /api/inbounds`), синхронизации с дочерней нодой (`fetch_managed_node_inbounds`) и загрузке `tachyon-ui.json` автоматически очищаются устаревшие поля `extras` от предыдущего протокола, неактивные `reality_*`/`tls.*`-поля при смене `tls.mode` и `transport`/`multiplex` на несовместимых протоколах.
  - В формах `saveInbound` и `saveOutbound` (`src/ui.html`) устранено наследование чужих `extras`, неактивных полей `TLS`/`REALITY` из скрытых вкладок и ключей `#out-settings` при переключении типа исходящего подключения.

### Проверки

- Модульные и интеграционные тесты (`cargo test`, включая `test_mtproto_outbound_and_inbound_normalize_62char_secret_to_32hex`), `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, проверка JS-синтаксиса `src/ui.html` (`node --check`).

## v0.4.9 (2026-11-27)

### Новые возможности и улучшения

- **Установщик `install.sh` и обновление панели (`install.sh`)**:
  - При запуске `install.sh` без локального архива бинарник `tachyon-ui` теперь автоматически скачивается из последнего релиза `Dushnilin/tachyon-ui` под архитектуру (`linux-amd64` / `linux-arm64`) с безопасной распаковкой.
  - В CLI `/usr/local/bin/tachyon-panel` добавлена команда **`update-panel`** (и пункт в интерактивном меню) для быстрого обновления панели с GitHub Releases с сохранением параметров службы `systemd`.
- **Чистый интерфейс базового режима и фиксы дашборда (`src/grant.rs`, `src/api.rs`, `src/ui.html`)**:
  - Убран избыточный баннер активации ключа доступа из базового интерфейса и настроек.
  - Исправлен вызов отсутствовавшей функции `fmtDateTime` в бейдже L7-здоровья `Outbounds` (`renderOutboundHealthBadgeHTML`) и устранено наложение названия протокола на счётчик активных сессий в карточке «Стек протоколов и подсистемы `tachyon-core`».
- **Полная двуязычная документация со скриншотами (`README.md`, `README.ru.md`, `docs/`)**:
  - Подготовлен сводный путеводитель `00-complete-guide.md`, выровнена нумерация модульных глав `00..10.md` на RU и EN и обновлены все 68 скриншотов (`34 RU + 34 EN`, `1440×900`).

## v0.4.8 (2026-11-27)

### Исправления и улучшения

- **Кластер Master → Child: синхронизация лимитов/устройств и отображение `cluster-link-*` (`src/cluster.rs`, `src/api.rs`, `src/ui.html`)**:
  - В `cluster::build_sync_payload_for_subs` и `POST /api/inbounds/sync-clients` добавлена синхронизация `sub_configs` (`device_limit`, `strict_hwid`, `devices`, `remark`, `traffic_reset_strategy`, настройки `On-Hold`) и расчёт `effective_ip_limit = device_limit.max(ip_limit)`: дочерние панели теперь зеркалят реальный лимит и привязанные на Master HWID-устройства вместо отображения `0 / ∞ устр.`.
  - При удалении подписки через `delete_sub_ids` (без `inbound_ids`) на дочерней ноде очищается также её `sub_configs`.
  - В таблице подписок, модальном окне и 360°-инспекторе (`src/ui.html`) служебная подписка межсерверной маршрутизации `cluster-link-*` помечена бейджем `Служебная · Кластер` и `Master → Child · ∞` (без ложного `default_device_limit = 3` в редакторе), а для активных подписок дополнительно выводится живой счётчик онлайн-IP.
- **Безопасность и документация грантов (`src/main.rs`, `src/grant.rs`, `docs/`)**:
  - Из публичного бинарника, CLI и пользовательской документации убраны команды генерации ключей и выпуска токенов доступа (в коде панели оставлена только верификация подписи); в документации указано обращение к разработчику для получения гранта.

### Проверки

- Модульные и интеграционные тесты (`cargo test`, включая `cluster_sync_clients_propagates_sub_config_device_limit_and_devices`), `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, проверка JS-синтаксиса `src/ui.html` (`node --check`).

## v0.4.7 (2026-11-27)

### Новые возможности

- **Полная поддержка многотранспортного `TewFai` (`src/store.rs`, `src/config_gen.rs`, `src/sub_gen.rs`, `src/api.rs`, `src/ui.html`)**:
  - Поддержана работа нескольких носителей в одном профиле и входящем/исходящем узле (`quic`, `tcp`, `http` с настраиваемой гонкой каналов `race_delay_ms`), обфускация `QUIC`-дейтаграмм (`salamander`, `gecko` с диапазоном `packet_size`), отдельный `HTTP`-носитель (`xhttp`, `ws`, `grpc`, `httpupgrade`), живой `fallback` для `TCP`/`HTTP` и `QUIC`/`HTTP/3` (автоматически отключается при `REALITY`), а также `alt_endpoints` (`front://`, `gateway://`, `quic://`, `tcp://`, `http://`).
  - Добавлены клиентские параметры устойчивости в панель и подписки: адаптивный `TCP desync`, пул резервных `SNI` (`sni_pool`), ротация портов (`server_ports`) и таймауты контроля зависаний (`handover.stall_timeout_ms`, `handover.ping_timeout_ms`).
  - Добавлен готовый пресет **`TewfAI Multi-Carrier`** (`tewfai_multi`: `["quic", "tcp", "http"]` + `Salamander` + `XHTTP` + `desync` + `FEC` + `PQC` + `race_delay_ms: 250`) в конструктор инбаундов и каскадный реселлинг.
- **Файрвол, Auto-Healer и документация (`src/core_mgr.rs`, `src/api.rs`, `docs/`)**:
  - `inbound_firewall_rules` теперь открывает `TCP` и `UDP` строго по активным носителям `TewFai` и учитывает дополнительные порты/диапазоны из `tewfai_server_ports`.
  - В Auto-Healer добавлено обновление `tewfai_sni_pool` из результатов сканера `SNI`.
  - Обновлена двуязычная энциклопедия протоколов ([docs/ru/09-protocols-encyclopedia.md](docs/ru/09-protocols-encyclopedia.md), [docs/en/09-protocols-encyclopedia.md](docs/en/09-protocols-encyclopedia.md)).

### Исправления и стабильность

- **Редактор исходящего `TewFai` и экспорт в подписки (`src/ui.html`, `src/config_gen.rs`, `src/sub_gen.rs`, `src/api.rs`)**:
  - Узел `TewFai` в `#modal-outbound` отделён от `TUIC`: удалено несовместимое поле `congestion_control`, добавлены все нативные поля `TewFai` и автоматическая очистка устаревших записей при генерации конфигурации `tachyon-core`.
  - В нативном JSON-экспорте (`tachyon_json_profile`) устранена выгрузка невалидного булева флага `"quic": true` на исходящих подключениях и восстановлен экспорт `pqc`, `mtu`, `inner_cipher`, `desync`, `quic.obfs`, `http_transport`, `sni_pool`, `server_ports`, `race_delay_ms` и таймеров `handover`; аналогично расширены ссылки `tewfai://`.
  - Исправлена проверка конфликта порта `443/tcp` с `NGINX`: `TewFai` исключается из списка TCP-слушателей на `:443` только при конфигурации `quic`-only.

### Проверки

- Модульные и интеграционные тесты: `126 passed; 0 failed; 1 ignored`, `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, проверка JS-синтаксиса `src/ui.html` (`node --check`) и прямая валидация сгенерированных серверного и клиентского JSON-конфигов через `tachyon-core check`.

## v0.4.6 (2026-11-26)

### Новые возможности

- **SmartDNS v2: интеграция с `tachyon-lists` и гибкая маршрутизация выхода (`src/smart_dns.rs`, `src/config_gen.rs`, `src/api.rs`, `src/ui.html`)**:
  - Поддержка загрузки и индивидуального выбора списков доменов `tachyon-lists` (`.lst`), настройка правил маршрутизации по каждому списку и выбор точки выхода трафика (локация панели, конкретный исходящий `outbound` или дочерняя нода кластера через локальные SOCKS5-мосты `tachyon-core`).
- **Двуязычная энциклопедия протоколов ([docs/ru/09-protocols-encyclopedia.md](docs/ru/09-protocols-encyclopedia.md), [docs/en/09-protocols-encyclopedia.md](docs/en/09-protocols-encyclopedia.md))**:
  - Подробные описания простыми словами и принципы работы каждого поддерживаемого протокола, начиная с собственного протокола **TewFai**.
- **Плоский JSON-формат подписки для клиентов Tachyon, балансировщики по странам и фикс `masque://` (`src/sub_gen.rs`, `src/api.rs`)**:
  - Для `User-Agent`, содержащего `Tachyon`, отдаётся плоский JSON-профиль `tachyon_json_profile`: все листовые `outbounds` (без `__tachyon_hidden`), `endpoints` и все `urltest`-балансировщики (режимные `auto`, `stable-ewma`, `reality-fast`, `quic-h3`, `failover-chain` и страновые группы вида `🇩🇪 Германия (Авто)`, `🇫🇮 Финляндия (Авто)` и др. с фильтрацией по реальным тегам листьев и без синтетических `selector`/`direct`/`block`), что устраняет скрытие узлов (`tewfai`, `trusttunnel`, `openconnect`, `tg`) при импорте; в `masque://` URI добавлен обязательный параметр `uri=https://<host>:<port>/.well-known/masque/ip/*/*/`.
- **Руководство по единой подписке для роутера Tachyon 2.0 ([docs/ru/10-tachyon-router-subscription-guide.md](docs/ru/10-tachyon-router-subscription-guide.md), [docs/en/10-tachyon-router-subscription-guide.md](docs/en/10-tachyon-router-subscription-guide.md))**:
  - Подробная инструкция по разметке стран инбаундов, настройке страновых/режимных балансировщиков, постоянной ссылке Covert Knock, импорту нативного JSON-профиля на роутере OpenWrt/Entware и диагностике типичных проблем.

### Исправления и стабильность

- **Парсер `synced_nodes` и балансировщик `auto` (`src/sub_gen.rs`, `src/store.rs`)**:
  - Введён строгий белый список схем прокси в начале строки и отсечение HTML/XML/JS (проверка `Content-Type` и префикса тела ответа); отключён HTTP-скрейпинг HTML для `managed_tachyon_node`, добавлена автоочистка битых тегов из `synced_nodes` и `sub_configs[].balancers[].inbound_tags` при загрузке.
- **Экспорт `Master → Child` в `Outbounds` и форма `#modal-outbound` (`src/cluster.rs`, `src/sub_gen.rs`, `src/config_gen.rs`, `src/api.rs`, `src/ui.html`)**:
  - Изолированы контексты сертификатов (`CertLookupCtx::remote()` / `build_client_outbound_json_for_remote`): домен Master больше не подставляется в `tls.server_name` дочерних нод, а для самоподписанных сертификатов и IP-подключений автоматически выставляется `"insecure": true`.
  - В WireGuard/AmneziaWG выделение `wg_client_ip` привязано к фактической подсети `wg_local_address` с синхронизацией `link_wg_client_ip` в `endpoints` на Master.
  - Протоколы `snell` (`4..=6`, фоллбэк `5`) и `mtproto` (`transport: "padded_intermediate"` с сохранением полного 60-символьного `ee...` FakeTLS-секрета) приведены к требованиям валидации `tachyon-core 0.6.8`.
  - В `auto_export_outbounds` добавлены пропуск loopback-слушателей и служебных протоколов (`cloudflared`, `socks`, `mixed`, `http`, `mtproto`, `shadowtls`) и дедупликация по `(protocol, port)`.
  - В форме `#modal-outbound` и таблице `#outbounds` добавлены очистка управляемых ключей в `#out-settings`, чекбокс `insecure`, поддержка TLS для `tewfai`, `alpn: ["http/1.1"]` для `ws`/`httpupgrade` и вывод `IP:порт` из `peers[0]` для WG/AWG.
- **L7-чекер `Outbounds` и отображение статусов/пинга (`src/store.rs`, `src/core_mgr.rs`, `src/sub_gen.rs`, `src/ui.html`)**:
  - Проверка «Пинг и Failover» переведена на L7-пробы через Clash API `GET /proxies/<tag>/delay` с автоматическим TCP-фоллбэком при остановленном ядре; структура `OutboundHealthInfo` сохраняет `probe_mode` и текст ошибки; добавлена поддержка failover для WG/AWG и `node-*`, колонка «Статус / Пинг» в таблице выходов и подробный вывод ошибок.
- **NGINX (`access_log off;` и шаблон) и компактные `route.rules` (`src/acme_mgr.rs`, `src/config_gen.rs`)**:
  - В `http {}` добавлен `access_log off;` (устранено падение `nginx -t` на правах `/var/log/nginx/access.log`), добавлены `map $http_upgrade $connection_upgrade`, `ssl_session_cache shared:SSL:10m` и синхронизация IPv6 (`NginxSystemEnv::has_ipv6`); повторяющиеся правила маршрутизации подписок сворачиваются в компактные массивы `"inbound": [...]`.
- **Real IP за `Unified 443 Front` (`src/acme_mgr.rs`, `src/api.rs`, `src/ui.html`)**:
  - Добавлены предупреждения при совмещении REALITY и SmartDNS на `:443` и защита `/dns-bind/<token>` от привязки loopback-адресов (`127.0.0.1` / `::1`, HTTP `400 loopback_client_ip`).

### Проверки

- Модульные и интеграционные тесты: `122 passed; 0 failed` (`cargo test`), `cargo fmt --check` и `cargo clippy --all-targets -- -D warnings` без предупреждений.
- Сборка релизных бинарников под Linux (`x86_64` / `aarch64` `musl`) и Windows (`x86_64`).

## v0.4.5 (2026-11-26)

### Новые возможности

- **Встроенный SmartDNS / GeoHide + прозрачный SNI-прокси (`src/smart_dns.rs`, 0 новых зависимостей)**:
  - Поддержка **UDP/TCP `:53`** с автоматическим переходом с `0.0.0.0` на внешний IPv4 при конфликте `EADDRINUSE` (совместимость с `systemd-resolved` на Ubuntu/Debian), **DoH RFC 8484** (`/dns-query` и `/dns-query/<token>`), **DoT `:853`** (через `tokio-rustls`) и прозрачного **SNI-прокси** (`:443` TLS ClientHello SNI и `:80` HTTP Host) с выходом `direct` или через `socks5` (`tachyon-core`).
  - **6 встроенных пресетов** (`consoles` — PS5/Xbox/Nintendo, `ai` — ChatGPT/Claude/Gemini/Cursor/Perplexity/Grok, `streaming` — YouTube/Netflix/Spotify/Twitch/Disney+, `games`, `social`, `smarttv`), пользовательские домены (`custom_proxy_domains`), исключения (`bypass_domains`), встроенный AdBlock (`adblock_enabled` + `custom_block_domains`), возврат `NOERROR NODATA` для `AAAA` и `HTTPS`/`SVCB` на проксируемых доменах для защиты от обхода через IPv6/QUIC.
  - **Безопасность по умолчанию (`allow_public = false`)**: закрыт от злоупотреблений как Open Resolver / Open Proxy — неавторизованным клиентам отдаётся DNS `REFUSED` (`RCODE 5`), HTTP `403` на DoH и сброс SNI-соединения; даже авторизованным IP SNI-прокси разрешает только домены из активных правил проксирования и резолвит upstream напрямую без петли на локальный `:53`.
  - **Динамическая привязка IP и авто-файрвол**: одноразовая/DDNS-ссылка `GET /dns-bind/<token>` и автопривязка при обращении на `/dns-query/<token>` с настраиваемым `dynamic_ip_ttl_hours`, ротация токена с `constant_time_eq`, автоматическое управление правилами файрвола (`reconcile_firewall`), статистика и живой лог последних запросов в панели.
- **4-шаговый Мастер быстрой настройки SmartDNS (`#smartdns`, `openSmartDnsWizard()`)**:
  - Диагностика окружения (`GET /api/smart-dns/probe` — внешний IPv4, порты `53/80/443/853`, `systemd-resolved`, TLS, кандидаты SOCKS5), выбор из 4 сценариев (`console_tv`, `ai_work`, `full_geohide`, `adblock_only`), авторизация текущего IP в 1 клик, применение через `POST /api/smart-dns/wizard-apply` и готовые карточки подключения для консолей, SmartTV, DoH, DoT и DDNS.
- **Постоянная скрытая ссылка Tachyon Covert Knock (`<sub_id>.p.<hmac24>`)**:
  - 96-битный HMAC-SHA256 от `knock_secret`, который **не истекает** при фоновом автообновлении во всех клиентах (`Tachyon`, `Tachyon-Proxy`, `Tachyon-Win`, `v2rayN`, `Happ`, роутеры) и мгновенно отзывается кнопкой «Ротация секретов». В UI постоянная ссылка выводится первой с бейджем `Не истекает`, а прежний 5-минутный токен явно подписан как временный.
- **Личная подписка со сторонними серверами в базовом режиме (без ключа доступа)**:
  - Разрешена работа одной персональной подписки со сторонними источниками/узлами (включая кастомный `User-Agent` и `x-hwid`) с полной изоляцией сторонних каскадных инбаундов (`inb-cascade-*`, `inb-mc-*`) от других подписок, профилей, Telegram-бота, биллинга, ваучеров, быстрых приглашений и межсерверной синхронизации (`tachyon_sync=1`), со скрытием коммерческих кнопок на портале и свободной настройкой лимита устройств владельцем.
- **Двуязычная документация по SmartDNS / GeoHide**:
  - Добавлены подробные руководства [docs/ru/08-smartdns-geohide-guide.md](docs/ru/08-smartdns-geohide-guide.md) и [docs/en/08-smartdns-geohide-guide.md](docs/en/08-smartdns-geohide-guide.md), обновлены `README.ru.md` и `README.md`.

### Исправления и стабильность

- **Учёт устройств без `X-HWID`**: в `handle_subscription` добавлена дедупликация `fp:`-записей по `client_ip`, чтобы адаптивный перебор разных `User-Agent` с одного устройства без `X-HWID` не исчерпывал лимит устройств за один цикл обновления.
- **Импорт сторонних `vless://`-ссылок**: добавлена нормализация нестандартных значений `uTLS fingerprint` (например, `hellochrome_120` → `chrome`) для совместимости с клиентами на базе `sing-box` и `tachyon-core`.
- **Подписи трафика на дашборде**: карточки и суммарные счётчики трафика переименованы в «Исходящий» / «Всего исходящего» и «Входящий» / «Всего входящего» (вместо неоднозначных «Загрузка» / «Скачивание»).

### Проверки

- Модульные и интеграционные тесты: `110 passed; 0 failed; 1 ignored`.
- Проверка синтаксиса JS в `src/ui.html`, `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings` без предупреждений и релизные сборки под `windows-amd64`, `linux-amd64` (`musl`) и `linux-arm64` (`musl`).

## v0.4.4 (2026-11-26)

### Новые возможности

- **Экспорт инбаундов личных управляемых серверов (`managed_tachyon_node`) в `Outbounds`**: реализована работа личных серверов в качестве исходящих подключений и мостов на основной панели в базовом режиме без ключа доступа. Добавлены выбор отдельных инбаундов во вкладке «Входящие» и модальное окно «Из личной ноды» во вкладке «Исходящие», опция автоэкспорта для ролей `relay` и `hybrid`, выделенный сервисный клиент `cluster-link-*` (защищённый от удаления при обычной синхронизации подписок), а также автоматическая синхронизация привязанных `Outbounds` при изменении параметров на дочернем сервере и при фоновом опросе.

### Исправления и стабильность

- **Подключение `tachyon_node` в базовом режиме**: добавлена нормализация URL с путями подписок (`/sub/<id>`, `/static/feed/<id>`, `/cdn/v2/<id>`, `/rss/updates/<id>`) с автоматическим извлечением `remote_sub_id`, скрытие и сброс автоподставляемых полей эмуляции клиента (`User-Agent` / `HWID` / `OS`), скрытие неактуального блока каскадной перепродажи для `managed_tachyon_node`, а также понятное сообщение при попытке каскадной перепродажи сторонней подписки без ключа доступа.
- **Экспорт REALITY SNI**: исправлен выбор `server_name` для клиентских конфигураций REALITY — если `tls.server_name` не задан, используется хост из `tls.reality_handshake_server` (без порта), что исключает пустой SNI в экспортируемых конфигурациях и привязанных `Outbounds`.
- **Генератор и проверка конфигурации NGINX**: устранены дубликаты `location` в masquerade-блоке `127.0.0.1:18080` профиля `Unified 443 Front`, добавлено автоопределение версии NGINX (`listen ... ssl http2;` для версий ниже `1.25.1` и `http2 on;` для `1.25.1` и выше), автоопределение пользователя воркеров (`user`) из существующего `nginx.conf` или `/etc/passwd`, а также проверка через `nginx -t -e /dev/stderr` для NGINX `1.19.5` и выше.

### Проверки

- Модульные и интеграционные тесты: `99 passed; 0 failed`.
- Проверка синтаксиса JS в веб-интерфейсе, `clippy` без предупреждений и релизная сборка под Windows (`amd64`) и Linux (`amd64`, `arm64`).

## v0.4.3 (2026-11-26)

Сводный релиз изменений за период `2026-11-24 — 2026-11-26`.

### Новые возможности

- **Управление личными дочерними серверами во вкладке «Входящие» (`Master → Child API`)**: добавлен отдельный тип подключения для собственных серверов с `tachyon-ui`, работающий в базовом режиме без ключа доступа. В панели появился кластерный API-токен с перевыпуском в один клик и защитой от подключения сервера к самому себе, переключатель серверов прямо во вкладке «Входящие» с кэшем при недоступности узла, полноценное управление входящими подключениями на удалённых серверах, прямая мультилокационная выдача в подписки и Clash-профили с выбором нужных серверов, а также фоновая синхронизация клиентов, трафика и квот.
- **Профиль `Unified 443 Front` и управляемый NGINX**: добавлена работа панели, L7-маршрутов, REALITY и UDP-протоколов через единый порт `443` с изолированным loopback masquerade на порту `18080`. Появилось применение сгенерированной конфигурации NGINX прямо из панели с автоматической резервной копией, проверкой `nginx -t`, перезагрузкой и откатом при ошибке, а также настройка автоматической перезагрузки NGINX после обновления сертификата ACME.
- **Офлайн-ключи доступа по отпечатку хоста**: добавлено отображение уникального отпечатка сервера (`TH-XXXX-XXXX-XXXX`) в настройках и по флагу `--host-fp`, а также активация и сброс ключа доступа в веб-интерфейсе. Все локальные протоколы, неограниченное число собственных подписок, балансировщики, маршрутизация и личные серверы полностью доступны в базовом режиме; подключение и ретрансляция сторонних внешних подписок открываются по ключу.
- **Веб-стек Dual HTTP+HTTPS, `SiteEngine` и автоматизация ACME**: реализован одновременный приём HTTP и HTTPS на одном порту, горячий ребинд портов и сертификатов, диагностика активных слушателей, встроенный движок публичных сайтов (6 многостраничных шаблонов, загрузка своего `.zip`, активный Honeypot), а также нативный выпуск и 30-дневное автопродление сертификатов Let's Encrypt (HTTP-01 и Cloudflare DNS-01) и SAN Self-Signed.
- **16 тем оформления и ускорение веб-интерфейса**: добавлены 13 тёмных и 3 светлые темы вместе с редактором пользовательских тем, предсжатие `gzip`, кэширование `ETag` / `304` и неблокирующая отдача данных интерфейса.
- **Файрвол, stealth-подписки и маршрутизация**: добавлена безопасная синхронизация правил `UFW`, `firewalld` и `iptables` с защитой ручных правил администратора и SSH, 4-уровневая защита подписок с `Covert Knock`, полиморфные пути и брендинг портала, расширенное управление наборами правил (`rule-sets`) и маршрутами в консоли, поддержка всех 12 режимов `urltest`, `selector` и цепочек `chain`, расширенный стек протоколов, `Live Connections Dock`, режим скрытия приватных данных (`Alt+P`), палитра команд (`Ctrl+K`), встроенный Telegram-бот с Mini App и кольцевой буфер откатов конфигурации.
- **Адаптивный интерфейс и документация**: переработана вёрстка панели и пользовательского портала под экраны смартфонов и планшетов; подготовлена двуязычная документация на русском и английском языках с наглядными иллюстрациями.

### Исправления и стабильность

- **NaiveProxy HTTP/3 QUIC и MASQUE HTTP/3**: устранена ошибка TLS-рукопожатия при несовпадении SNI с доменом выпущенного сертификата, а также таймаут HTTP `504` при проверке задержки подключений MASQUE HTTP/3.
- **Генератор конфигураций NGINX**: устранено падение `nginx -t` на длинных доменах и поддоменах, разделены контексты `stream` и `http` с переключателем режимов просмотра (`Сниппет`, `Раздельно stream + http`, `Полный nginx.conf`), добавлены проверка дубликатов SNI, предупреждение о занятом порте `443/tcp`, корректная генерация без домена (по IP) и принудительный сброс конфликтующих веб-портов при применении профиля `Unified 443 Front`.
- **Учёт онлайна и трафика по нескольким подпискам**: исправлена ситуация, когда при нескольких подписках и устройствах отображалось только первое устройство, отключённые клиенты оставались в статусе онлайн, а трафик и адреса остальных устройств учитывались некорректно.
- **Стабильность интерфейса, бота и ядра**: исправлено переименование идентификатора клиента без создания дубликата, улучшено отображение конфигураций и текстовых файлов на смартфонах, повышена надёжность фонового продления сертификатов TLS/ACME, работы Telegram-бота и перезапусков `tachyon-core`.

### Проверки

- Модульные и интеграционные тесты: `97 passed; 0 failed`.
- Проверка синтаксиса JS в веб-интерфейсе и сборка под Windows (`amd64`) и Linux (`amd64`, `arm64`) без предупреждений.
