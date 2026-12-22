# 2026-09-11 01:56:31 by RouterOS 7.24.2
# software id = 0JUG-TNFT
#
# model = CRS328-24P-4S+
# serial number = A1A10A78FCB6
/interface bridge
add admin-mac=74:4D:28:34:D3:10 auto-mac=no comment=defconf name=BridgeMain
/interface vlan
add interface=BridgeMain name=VlanCTF vlan-id=30
add interface=BridgeMain name=VlanEdu vlan-id=20
add interface=BridgeMain name=VlanMng vlan-id=10
/interface list
add name=lan
/ip pool
add name=PoolMng ranges=10.0.10.10-10.0.10.100
add name=PoolEdu ranges=10.0.20.10-10.0.20.100
add name=PoolCTF ranges=10.0.30.10-10.0.30.100
add name=PoolLAN ranges=192.168.100.50-192.168.100.99
/ip dhcp-server
add address-pool=PoolMng interface=VlanMng name=DHCPMng
add address-pool=PoolEdu interface=VlanEdu name=DHCPEdu
add address-pool=PoolCTF interface=VlanCTF name=DHCPCTF
add address-pool=PoolLAN interface=BridgeMain lease-time=1w name=DHCPLAN
/interface bridge port
add bridge=BridgeMain comment=defconf interface=ether3
add bridge=BridgeMain comment=defconf interface=ether4
add bridge=BridgeMain comment=defconf interface=ether5
add bridge=BridgeMain comment=defconf interface=ether6
add bridge=BridgeMain comment=defconf interface=ether7
add bridge=BridgeMain comment=defconf interface=ether8
add bridge=BridgeMain comment=defconf interface=ether9
add bridge=BridgeMain comment=defconf interface=ether10
add bridge=BridgeMain comment=defconf interface=ether11
add bridge=BridgeMain comment=defconf interface=ether12
add bridge=BridgeMain comment=defconf interface=ether13
add bridge=BridgeMain comment=defconf interface=ether14
add bridge=BridgeMain comment=defconf interface=ether15
add bridge=BridgeMain comment=defconf interface=ether16
add bridge=BridgeMain comment=defconf interface=ether17
add bridge=BridgeMain comment=defconf interface=ether18
add bridge=BridgeMain comment=defconf interface=ether19
add bridge=BridgeMain comment=defconf interface=ether20
add bridge=BridgeMain comment=defconf interface=ether21
add bridge=BridgeMain comment=defconf interface=ether22
add bridge=BridgeMain comment=defconf interface=ether23
add bridge=BridgeMain comment=defconf interface=ether24
/ip neighbor discovery-settings
set discover-interface-list=lan
/interface list member
add interface=BridgeMain list=lan
/ip address
add address=192.168.100.1/24 comment=defconf interface=BridgeMain network=\
    192.168.100.0
add address=192.168.0.2/24 interface=ether1 network=192.168.0.0
add address=10.0.10.1/24 interface=VlanMng network=10.0.10.0
add address=10.0.20.1/24 interface=VlanEdu network=10.0.20.0
add address=10.0.30.1/24 interface=VlanCTF network=10.0.30.0
/ip dhcp-client
add interface=ether1 name=client1 use-peer-dns=no use-peer-ntp=no
/ip dhcp-server network
add address=10.0.10.0/24 dns-server=8.8.8.8 gateway=10.0.10.1
add address=10.0.20.0/24 dns-server=8.8.8.8 gateway=10.0.20.1
add address=10.0.30.0/24 dns-server=8.8.8.8 gateway=10.0.30.1
add address=192.168.100.0/24 dns-server=1.1.1.1 gateway=192.168.100.1
/ip dns
set allow-remote-requests=yes servers=8.8.8.8,1.1.1.1
/ip dns static
add address=192.168.100.100 name=pve.navis.pp.ua type=A
add address=192.168.100.10 name=ctf.navis.pp.ua type=A
/ip firewall address-list
add address=192.168.100.0/24 list=fal
add address=192.168.100.99 comment="Admin Windows" list=MgmtHosts
add address=192.168.100.100 comment=Proxmox list=MgmtHosts
/ip firewall filter
add action=accept chain=input comment="Allow management from trusted hosts" \
    dst-port=22,8291 in-interface=BridgeMain protocol=tcp src-address-list=\
    MgmtHosts
add action=reject chain=input connection-state=new dst-port=8291 protocol=tcp \
    reject-with=tcp-reset src-address-list=!fal
add action=accept chain=input comment="Allow established/related input" \
    connection-state=established,related
add action=drop chain=input comment="Drop invalid input" connection-state=\
    invalid
add action=accept chain=input comment="Allow admin from Management" \
    src-address=10.0.10.0/24
add action=accept chain=input comment="Allow ICMP from LAN" in-interface=\
    BridgeMain protocol=icmp src-address=192.168.100.0/24
add action=accept chain=input comment="Allow DNS UDP from Proxmox" \
    dst-address=192.168.100.1 dst-port=53 protocol=udp src-address=\
    192.168.100.100
add action=accept chain=input comment="Allow DNS TCP from Proxmox" \
    dst-address=192.168.100.1 dst-port=53 protocol=tcp src-address=\
    192.168.100.100
add action=drop chain=input comment="Default DROP input"
add action=accept chain=forward comment="Allow established/related forward" \
    connection-state=established,related
add action=drop chain=forward comment="Drop invalid forward" \
    connection-state=invalid
add action=accept chain=forward comment=\
    "Allow Internet access for all segments" out-interface=ether1
add action=accept chain=forward comment="Allow Management to Education" \
    in-interface=VlanMng out-interface=VlanEdu
add action=accept chain=forward comment="Allow Management to CTF" \
    in-interface=VlanMng out-interface=VlanCTF
add action=accept chain=forward comment="Allow Management to LAN" \
    in-interface=VlanMng out-interface=BridgeMain
add action=drop chain=forward comment="Default DROP forward"
/ip firewall nat
add action=src-nat chain=srcnat dst-address=192.168.0.1 out-interface=ether1 \
    src-address=0.0.0.0 to-addresses=192.168.0.2
add action=masquerade chain=srcnat comment=\
    "Masquerade for all internal networks" out-interface=ether1
/ip route
add distance=1 dst-address=0.0.0.0/0 gateway=192.168.0.1
/ip service
set ftp disabled=yes
set telnet disabled=yes
set api disabled=yes
set api-ssl disabled=yes
/system clock
set time-zone-name=Europe/Kiev
/system identity
set name="Welthauptstadt Germania"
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
set allowed-interface-list=lan
/tool mac-server mac-winbox
set allowed-interface-list=lan
