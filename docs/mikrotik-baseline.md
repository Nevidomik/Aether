# Базова конфігурація MikroTik CRS328

Документ описує цільову конфігурацію `151-CyberLab` для MikroTik CRS328-24P-4S+ із RouterOS 7.24.2.

> Статус: конфігурація підготовлена, але ще не застосована до пристрою.

Файл: [`../configs/mikrotik/crs328-baseline.rsc`](../configs/mikrotik/crs328-baseline.rsc).

## Ролі портів

| Порти | Режим | Призначення |
| --- | --- | --- |
| `ether1` | WAN | DHCP client |
| `ether2` | Tagged trunk | VLAN 20/30/40 до другого NIC Proxmox |
| `ether3–ether4` | Access VLAN 10 | Management, перший NIC Proxmox |
| `ether5–ether6` | Access VLAN 50 | Телевізори |
| `ether7–ether8` | Access VLAN 10 | Викладачі й адміністратори |
| `ether9–ether20` | Access VLAN 20 або 30 | Перемикна зона Education/CTF |
| `ether21–ether24` | Access VLAN 20 | Постійна Education |

SFP+ порти не використовуються в базовій конфігурації.

## VLAN та адресація

| VLAN | Назва | Підмережа | Шлюз | DHCP |
| ---: | --- | --- | --- | --- |
| 10 | Management | `192.168.10.0/24` | `192.168.10.1` | `.100–.199`, 7 днів |
| 20 | Education | `192.168.20.0/24` | `192.168.20.1` | `.100–.250`, 1 день |
| 30 | CTF | `192.168.30.0/24` | `192.168.30.1` | `.100–.250`, 8 годин |
| 40 | DMZ | `192.168.40.0/24` | `192.168.40.1` | Немає |
| 50 | AV/IoT | `192.168.50.0/24` | `192.168.50.1` | `.100–.199`, 7 днів |

Зарезервовані адреси:

- `192.168.10.10` — Proxmox VE;
- `192.168.40.10` — dashboard або reverse proxy;
- `192.168.50.10–192.168.50.11` — телевізори після визначення MAC-адрес.

Для DMZ використовуються статичні адреси. Телевізори спочатку отримують динамічні адреси, після чого їхні leases перетворюються на статичні reservations.

## WAN, DNS і NAT

`ether1` отримує адресу, default route та параметри мережі через DHCP. Активна резервна статична адреса на WAN відсутня.

Клієнти використовують адресу шлюзу свого VLAN як DNS. MikroTik обслуговує локальні записи та пересилає зовнішні запити до `1.1.1.1` і `8.8.8.8`.

Вихідний трафік мереж `192.168.0.0/16` маскується через WAN. Вхідні перенаправлення портів не налаштовані.

## Політика firewall

| Джерело | Дозволено |
| --- | --- |
| Management | Усі внутрішні VLAN та Інтернет |
| Education | Інтернет |
| CTF | Інтернет і сервіси безпосередньо у VLAN 30 |
| DMZ | HTTP/HTTPS і NTP до Інтернету |
| AV/IoT | DNS, NTP і HTTPS до `192.168.40.10` |
| WAN | Лише відповіді на встановлені з'єднання та DHCP client |

Увесь інший міжсегментний трафік відкидається. SSH і Winbox доступні лише з Management VLAN. Telnet, FTP, WebFig та API вимкнені. IPv6 вимкнений до окремого проєктування IPv6 firewall.

## Режими Education і CTF

Стандартний режим — Education: `ether9–ether20` мають PVID 20.

Увімкнути CTF-режим:

```routeros
/system script run mode-ctf
```

Повернути Education-режим:

```routeros
/system script run mode-education
```

Скрипти змінюють PVID усіх перемикних портів і перезапускають їх на дві секунди, щоб клієнти повторно отримали DHCP-адреси. Вибраний режим зберігається після перезавантаження.

## Застосування baseline

Перед застосуванням необхідно:

- зберегти актуальний binary backup поза Git;
- забезпечити локальний або консольний доступ;
- підключити адміністративний комп'ютер до `ether3`, `ether4`, `ether7` або `ether8`;
- завантажити `crs328-baseline.rsc` як `flash/crs328-baseline.rsc`, якщо у файловому сховищі пристрою наявний каталог `flash`;
- перевірити синтаксис файла без застосування змін.

```routeros
/import file-name=flash/crs328-baseline.rsc verbose=yes dry-run
```

Очікуваний результат — `No syntax errors found in the import file`.

Команда нижче видаляє поточну конфігурацію пристрою. Її слід виконувати лише під час погодженого вікна обслуговування.

```routeros
/system reset-configuration no-defaults=yes keep-users=yes skip-backup=yes run-after-reset=flash/crs328-baseline.rsc
```

Параметр `keep-users=yes` зберігає наявних користувачів і паролі, оскільки baseline навмисно не містить секції `/user`. Після перезавантаження MikroTik доступний за адресою `192.168.10.1` через Management-порти.

Якщо пароль адміністратора ще не встановлений, він задається інтерактивно й не зберігається в репозиторії.

```routeros
/password
```

## Перевірка

Перевірити VLAN і апаратне прискорення:

```routeros
/interface bridge port print
```

```routeros
/interface bridge vlan print
```

Перевірити DHCP, маршрути й firewall:

```routeros
/ip dhcp-server print detail
```

```routeros
/ip dhcp-client print detail
```

```routeros
/ip route print detail
```

```routeros
/ip firewall filter print stats
```

Перевірити служби керування:

```routeros
/ip service print
```
