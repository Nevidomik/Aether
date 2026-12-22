# Частковий імпорт конфігурації MikroTik

## Симптоми

- після імпорту відсутня частина конфігурації;
- hostname залишається `MikroTik`;
- сесія Terminal розривається під час вставлення `.rsc`.

## Причина

Після зміни bridge або Management VLAN інтерактивне з'єднання розірвалося, тому решта вставлених у Terminal команд не потрапила на пристрій.

## Діагностика

```routeros
/interface bridge port print detail without-paging
```

```routeros
/interface bridge vlan print detail without-paging
```

## Рішення

Зберегти baseline у `flash/`, перевірити його та запустити після чистого reset:

```routeros
/import file-name=flash/crs328-baseline.rsc verbose=yes dry-run
```

```routeros
/system reset-configuration no-defaults=yes keep-users=yes skip-backup=yes run-after-reset=flash/crs328-baseline.rsc
```

## Перевірка

- hostname — `151-CyberLab`;
- gateway Management — `192.168.10.1`;
- bridge ports не містять посилань виду `bridge=*...`;
- VLAN 10/20/30/40/50 і hardware offload активні.

## Профілактика

Не вставляти повний baseline у Terminal. Перед застосуванням використовувати `dry-run`, а імпорт виконувати через `run-after-reset`.
