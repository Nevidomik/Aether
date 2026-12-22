# Конфігурації

Каталог містить санітизовані конфігурації інфраструктури. Паролі, ключі, токени та інші секрети в Git не зберігаються.

## MikroTik CRS328

| Файл | Призначення |
| --- | --- |
| [`mikrotik/crs328-baseline.rsc`](mikrotik/crs328-baseline.rsc) | Повна цільова конфігурація RouterOS 7.24.2 для застосування після `no-defaults=yes` |
| [`mikrotik/crs328-backup-2026-09-11.rsc`](mikrotik/crs328-backup-2026-09-11.rsc) | Санітизований export конфігурації до впровадження VLAN |

Baseline не містить облікових даних і DHCP reservations, для яких ще не відомі MAC-адреси. Порядок застосування та перевірки описано в [документації MikroTik](../docs/mikrotik-baseline.md).
