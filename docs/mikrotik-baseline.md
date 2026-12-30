# Базова конфігурація MikroTik CRS328

Документ описує застосування та перевірку baseline для MikroTik CRS328-24P-4S+ із hostname `151-CyberLab` та RouterOS 7.24.2.

> Статус: конфігурацію застосовано до пристрою 2026-12-22.

Файл: [`../configs/mikrotik/crs328-baseline.rsc`](../configs/mikrotik/crs328-baseline.rsc).

Мережева архітектура, VLAN, адресація, DHCP, DNS, маршрутизація, firewall і розподіл портів описані в [мережевій документації](network.md). Baseline є їхньою реалізацією в RouterOS.

## Особливості baseline

- WAN на `ether1` отримує адресу й маршрут через DHCP;
- bridge VLAN filtering та hardware offload використовуються для VLAN 10/20/30/40/50;
- SSH, Winbox і MAC Winbox доступні лише з Management;
- Telnet, FTP, WebFig, API, bandwidth server і MAC ping вимкнені;
- IPv6 вимкнений до окремого проєктування;
- паролі, ключі, серійний номер і software ID у файлі відсутні.

## Режими Education і CTF

Стандартний режим — Education: `ether9–ether20` мають PVID 20.

Увімкнути CTF:

```routeros
/system script run mode-ctf
```

Повернути Education:

```routeros
/system script run mode-education
```

Скрипти змінюють PVID перемикних портів і перезапускають їх на дві секунди для повторного отримання DHCP-адрес. Вибраний режим зберігається після перезавантаження.

## Застосування baseline

Перед застосуванням необхідно:

- зберегти актуальний binary backup поза Git;
- забезпечити локальний або консольний доступ;
- підключити адміністративний комп'ютер до Management-порту;
- завантажити файл як `flash/crs328-baseline.rsc`;
- перевірити синтаксис без застосування змін.

```routeros
/import file-name=flash/crs328-baseline.rsc verbose=yes dry-run
```

Очікуваний результат — `No syntax errors found in the import file`.

Наступна команда повністю видаляє поточну конфігурацію:

```routeros
/system reset-configuration no-defaults=yes keep-users=yes skip-backup=yes run-after-reset=flash/crs328-baseline.rsc
```

`keep-users=yes` зберігає користувачів і паролі, оскільки baseline не містить секції `/user`. Після перезавантаження MikroTik доступний за адресою `192.168.10.1` через Management-порти.

## Перевірка

```routeros
/interface bridge port print
```

```routeros
/interface bridge vlan print
```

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

```routeros
/ip service print
```
