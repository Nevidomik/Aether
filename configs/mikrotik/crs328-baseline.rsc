# Full baseline for MikroTik CRS328-24P-4S+
# Target: RouterOS 7.24.2
# Apply only after reset with no-defaults=yes.
# Passwords, keys and device identifiers are intentionally excluded.

:delay 10s

/interface bridge
add frame-types=admit-only-vlan-tagged name=bridge-main protocol-mode=rstp vlan-filtering=no

/interface vlan
add interface=bridge-main name=vlan10-management vlan-id=10
add interface=bridge-main name=vlan20-education vlan-id=20
add interface=bridge-main name=vlan30-ctf vlan-id=30
add interface=bridge-main name=vlan40-dmz vlan-id=40
add interface=bridge-main name=vlan50-av vlan-id=50

/interface list
add name=WAN
add name=INTERNAL
add name=MANAGEMENT
add name=MGMT_PORTS

/interface bridge port
add bridge=bridge-main comment="Proxmox tagged trunk" frame-types=admit-only-vlan-tagged ingress-filtering=yes interface=ether2
add bridge=bridge-main comment="Management access" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether3 pvid=10
add bridge=bridge-main comment="Proxmox management" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether4 pvid=10
add bridge=bridge-main comment="TV 1" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether5 pvid=50
add bridge=bridge-main comment="TV 2" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether6 pvid=50
add bridge=bridge-main comment="Teacher management 1" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether7 pvid=10
add bridge=bridge-main comment="Teacher management 2" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether8 pvid=10
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether9 pvid=20
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether10 pvid=20
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether11 pvid=20
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether12 pvid=20
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether13 pvid=20
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether14 pvid=20
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether15 pvid=20
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether16 pvid=20
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether17 pvid=20
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether18 pvid=20
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether19 pvid=20
add bridge=bridge-main comment="Switchable Education or CTF" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether20 pvid=20
add bridge=bridge-main comment="Permanent Education" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether21 pvid=20
add bridge=bridge-main comment="Permanent Education" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether22 pvid=20
add bridge=bridge-main comment="Permanent Education" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether23 pvid=20
add bridge=bridge-main comment="Permanent Education" frame-types=admit-only-untagged-and-priority-tagged ingress-filtering=yes interface=ether24 pvid=20

/interface bridge vlan
add bridge=bridge-main tagged=bridge-main vlan-ids=10
add bridge=bridge-main tagged=bridge-main,ether2 vlan-ids=20
add bridge=bridge-main tagged=bridge-main,ether2 vlan-ids=30
add bridge=bridge-main tagged=bridge-main,ether2 vlan-ids=40
add bridge=bridge-main tagged=bridge-main vlan-ids=50

/interface list member
add interface=ether1 list=WAN
add interface=vlan10-management list=INTERNAL
add interface=vlan20-education list=INTERNAL
add interface=vlan30-ctf list=INTERNAL
add interface=vlan40-dmz list=INTERNAL
add interface=vlan50-av list=INTERNAL
add interface=vlan10-management list=MANAGEMENT
add interface=ether3 list=MGMT_PORTS
add interface=ether4 list=MGMT_PORTS
add interface=ether7 list=MGMT_PORTS
add interface=ether8 list=MGMT_PORTS

/ip address
add address=192.168.10.1/24 interface=vlan10-management
add address=192.168.20.1/24 interface=vlan20-education
add address=192.168.30.1/24 interface=vlan30-ctf
add address=192.168.40.1/24 interface=vlan40-dmz
add address=192.168.50.1/24 interface=vlan50-av

/ip pool
add name=pool-management ranges=192.168.10.100-192.168.10.199
add name=pool-education ranges=192.168.20.100-192.168.20.250
add name=pool-ctf ranges=192.168.30.100-192.168.30.250
add name=pool-av ranges=192.168.50.100-192.168.50.199

/ip dhcp-server
add address-pool=pool-management authoritative=yes disabled=no interface=vlan10-management lease-time=30d name=dhcp-management
add address-pool=pool-education authoritative=yes disabled=no interface=vlan20-education lease-time=1d name=dhcp-education
add address-pool=pool-ctf authoritative=yes disabled=no interface=vlan30-ctf lease-time=8h name=dhcp-ctf
add address-pool=pool-av authoritative=yes disabled=no interface=vlan50-av lease-time=1w name=dhcp-av

/ip dhcp-server network
add address=192.168.10.0/24 dns-server=192.168.10.1 gateway=192.168.10.1
add address=192.168.20.0/24 dns-server=192.168.20.1 gateway=192.168.20.1
add address=192.168.30.0/24 dns-server=192.168.30.1 gateway=192.168.30.1
add address=192.168.50.0/24 dns-server=192.168.50.1 gateway=192.168.50.1

/ip dhcp-client
add add-default-route=yes default-route-distance=1 disabled=no interface=ether1 use-peer-dns=no use-peer-ntp=no

/ip dns
set allow-remote-requests=yes servers=1.1.1.1,8.8.8.8

/ip firewall address-list
add address=192.168.40.10 comment="Dashboard or reverse proxy" list=DASHBOARD

/ip firewall filter
add action=accept chain=input comment="Accept established and related" connection-state=established,related
add action=drop chain=input comment="Drop invalid" connection-state=invalid
add action=accept chain=input comment="Allow WAN DHCP replies" dst-port=68 in-interface-list=WAN protocol=udp src-port=67
add action=accept chain=input comment="Allow DHCP from internal VLANs" dst-port=67 in-interface-list=INTERNAL protocol=udp src-port=68
add action=accept chain=input comment="Allow DNS UDP from internal VLANs" dst-port=53 in-interface-list=INTERNAL protocol=udp
add action=accept chain=input comment="Allow DNS TCP from internal VLANs" dst-port=53 in-interface-list=INTERNAL protocol=tcp
add action=accept chain=input comment="Allow ICMP from internal VLANs" in-interface-list=INTERNAL protocol=icmp
add action=accept chain=input comment="Allow router management from VLAN 10" in-interface-list=MANAGEMENT
add action=drop chain=input comment="Drop all other traffic to router"
add action=accept chain=forward comment="Accept established and related" connection-state=established,related
add action=drop chain=forward comment="Drop invalid" connection-state=invalid
add action=accept chain=forward comment="Allow Management to internal VLANs" in-interface=vlan10-management out-interface-list=INTERNAL
add action=accept chain=forward comment="Allow Management to Internet" in-interface=vlan10-management out-interface-list=WAN
add action=accept chain=forward comment="Allow Education to Internet" in-interface=vlan20-education out-interface-list=WAN
add action=accept chain=forward comment="Allow CTF to Internet" in-interface=vlan30-ctf out-interface-list=WAN
add action=accept chain=forward comment="Allow DMZ web updates" dst-port=80,443 in-interface=vlan40-dmz out-interface-list=WAN protocol=tcp
add action=accept chain=forward comment="Allow DMZ NTP" dst-port=123 in-interface=vlan40-dmz out-interface-list=WAN protocol=udp
add action=accept chain=forward comment="Allow AV to dashboard HTTPS" dst-address-list=DASHBOARD dst-port=443 in-interface=vlan50-av out-interface=vlan40-dmz protocol=tcp
add action=accept chain=forward comment="Allow AV NTP" dst-port=123 in-interface=vlan50-av out-interface-list=WAN protocol=udp
add action=drop chain=forward comment="Drop all other forwarded traffic"

/ip firewall nat
add action=masquerade chain=srcnat comment="NAT internal networks to WAN" out-interface-list=WAN src-address=192.168.0.0/16

/ip service
set telnet disabled=yes
set ftp disabled=yes
set www disabled=yes
set ssh available-from=192.168.10.0/24 disabled=no
set www-ssl disabled=yes
set api disabled=yes
set winbox available-from=192.168.10.0/24 disabled=no
set api-ssl disabled=yes

/ip ssh
set strong-crypto=yes

/ip neighbor discovery-settings
set discover-interface-list=MANAGEMENT

/ipv6 settings
set disable-ipv6=yes

/system clock
set time-zone-name=Europe/Kyiv

/system identity
set name=151-CyberLab

/system ntp client
set enabled=yes mode=unicast

/system ntp client servers
add address=time.cloudflare.com
add address=time.google.com

/system script
add name=mode-education policy=read,write,test source={:foreach port in={"ether9";"ether10";"ether11";"ether12";"ether13";"ether14";"ether15";"ether16";"ether17";"ether18";"ether19";"ether20"} do={/interface bridge port set [find where interface=$port] pvid=20; /interface ethernet disable [find where name=$port]}; :delay 2s; :foreach port in={"ether9";"ether10";"ether11";"ether12";"ether13";"ether14";"ether15";"ether16";"ether17";"ether18";"ether19";"ether20"} do={/interface ethernet enable [find where name=$port]}; :log info "Ports ether9-ether20 switched to Education VLAN 20"}
add name=mode-ctf policy=read,write,test source={:foreach port in={"ether9";"ether10";"ether11";"ether12";"ether13";"ether14";"ether15";"ether16";"ether17";"ether18";"ether19";"ether20"} do={/interface bridge port set [find where interface=$port] pvid=30; /interface ethernet disable [find where name=$port]}; :delay 2s; :foreach port in={"ether9";"ether10";"ether11";"ether12";"ether13";"ether14";"ether15";"ether16";"ether17";"ether18";"ether19";"ether20"} do={/interface ethernet enable [find where name=$port]}; :log info "Ports ether9-ether20 switched to CTF VLAN 30"}

/system note
set note="__        __  _    ____  _   _ ___ _   _  ____ \
    \n \\ \\      / / / \\  |  _ \\| \\ | |_ _| \\ | |/ ___|\
    \n  \\ \\ /\\ / / / _ \\ | |_) |  \\| || ||  \\| | |  _ \
    \n   \\ V  V / / ___ \\|  _ <| |\\  || || |\\  | |_| |\
    \n    \\_/\\_/ /_/   \\_\\_| \\_\\_| \\_|___|_| \\_|\\____|\
    \n                                                \
    \n  ____          ____ ___ ____  _   _   _ _ _ _  \
    \n | __ )   /\\   | __ )_ _/ ___|| | | | | | | | | \
    \n |  _ \\  /  \\  |  _ \\| |\\___ \\| |_| | | | | | | \
    \n | |_) |/ /\\ \\ | |_) | | ___) |  _  | |_|_|_|_| \
    \n |____//_/  \\_\\|____/___|____/|_| |_| (_|_|_|_) \
    \n                                                \
    \n  ____  _   _ _   _ _ \
    \n |  _ \\| | | | \\ | | |\
    \n | |_) | | | |  \\| | |\
    \n |  _ <| |_| | |\\  |_|\
    \n |_| \\_\\\\___/|_| \\_(_)" show-at-cli-login=yes

/tool bandwidth-server
set enabled=no

/tool mac-server
set allowed-interface-list=none

/tool mac-server mac-winbox
set allowed-interface-list=MGMT_PORTS

/tool mac-server ping
set enabled=no

/interface bridge
set bridge-main vlan-filtering=yes
