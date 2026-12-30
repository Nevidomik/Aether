# Конфігурації

Каталог містить конфігурації інфраструктури.

## MikroTik CRS328

| Файл | Призначення |
| --- | --- |
| [`mikrotik/crs328-baseline.rsc`](mikrotik/crs328-baseline.rsc) | Повна цільова конфігурація RouterOS 7.24.2 для застосування після `no-defaults=yes` |
| [`mikrotik/crs328-backup-2026-09-11.rsc`](mikrotik/crs328-backup-2026-09-11.rsc) | export конфігурації до впровадження VLAN |

Порядок застосування та перевірки описано в [документації MikroTik](../docs/mikrotik-baseline.md).

## Proxmox VE

| Файл | Призначення |
| --- | --- |
| [`proxmox/interfaces.example`](proxmox/interfaces.example) | Конфігурація фізичних інтерфейсів і мостів вузла |
| [`proxmox/resolv.conf.example`](proxmox/resolv.conf.example) | Параметри DNS вузла |

Порядок відновлення описано в [документації сервера](../docs/proxmox-server.md#мережева-конфігурація-proxmox).
