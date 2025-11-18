(.venv-tuya) jdlopezva@pi:~/Documentos/IoT $ ip addr
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute 
       valid_lft forever preferred_lft forever
2: eth0: <BROADCAST,MULTICAST> mtu 1500 qdisc noop state DOWN group default qlen 1000
    link/ether 2c:cf:67:95:ff:21 brd ff:ff:ff:ff:ff:ff
3: wlan0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc pfifo_fast state UP group default qlen 1000
    link/ether 2c:cf:67:95:ff:22 brd ff:ff:ff:ff:ff:ff
    inet6 fe80::2ecf:67ff:fe95:ff22/64 scope link 
       valid_lft forever preferred_lft forever

(.venv-tuya) jdlopezva@pi:~/Documentos/IoT $ ip route
(.venv-tuya) jdlopezva@pi:~/Documentos/IoT $ sudo systemctl status dnsmasq
● dnsmasq.service - dnsmasq - A lightweight DHCP and caching DNS server
     Loaded: loaded (/lib/systemd/system/dnsmasq.service; enabled; preset: enabled)
     Active: active (running) since Mon 2025-11-17 19:50:20 -05; 15min ago
    Process: 908 ExecStartPre=/usr/share/dnsmasq/systemd-helper checkconfig (code=exited, status=0/SUCCESS)
    Process: 966 ExecStart=/usr/share/dnsmasq/systemd-helper exec (code=exited, status=0/SUCCESS)
    Process: 979 ExecStartPost=/usr/share/dnsmasq/systemd-helper start-resolvconf (code=exited, status=0/SUCCESS)
   Main PID: 978 (dnsmasq)
      Tasks: 1 (limit: 9567)
        CPU: 48ms
     CGroup: /system.slice/dnsmasq.service
             └─978 /usr/sbin/dnsmasq -x /run/dnsmasq/dnsmasq.pid -u dnsmasq -7 /etc/dnsmasq.d,.dpkg-dist,.dpkg-old,.dpkg-new --local-service --tru>

nov 17 20:05:28 pi dnsmasq-dhcp[978]: Paquete DHCP recibido en wlan0 que no tiene dirección
nov 17 20:05:32 pi dnsmasq-dhcp[978]: Paquete DHCP recibido en wlan0 que no tiene dirección
nov 17 20:05:36 pi dnsmasq-dhcp[978]: Paquete DHCP recibido en wlan0 que no tiene dirección
nov 17 20:05:40 pi dnsmasq-dhcp[978]: Paquete DHCP recibido en wlan0 que no tiene dirección
nov 17 20:05:44 pi dnsmasq-dhcp[978]: Paquete DHCP recibido en wlan0 que no tiene dirección
nov 17 20:05:48 pi dnsmasq-dhcp[978]: Paquete DHCP recibido en wlan0 que no tiene dirección
nov 17 20:05:52 pi dnsmasq-dhcp[978]: Paquete DHCP recibido en wlan0 que no tiene dirección
nov 17 20:05:56 pi dnsmasq-dhcp[978]: Paquete DHCP recibido en wlan0 que no tiene dirección
nov 17 20:06:00 pi dnsmasq-dhcp[978]: Paquete DHCP recibido en wlan0 que no tiene dirección
nov 17 20:06:04 pi dnsmasq-dhcp[978]: Paquete DHCP recibido en wlan0 que no tiene dirección

jdlopezva@pi:~/Documentos/IoT $ sudo ip link set eth up
Cannot find device "eth"
jdlopezva@pi:~/Documentos/IoT $ sudo ip link set eth0 up
jdlopezva@pi:~/Documentos/IoT $ ip addr show eth0 
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc pfifo_fast state UP group default qlen 1000
    link/ether 2c:cf:67:95:ff:21 brd ff:ff:ff:ff:ff:ff
    inet6 fe80::2ecf:67ff:fe95:ff21/64 scope link 
       valid_lft forever preferred_lft forever
jdlopezva@pi:~/Documentos/IoT $ sudo systemctl status dhcpcd
Unit dhcpcd.service could not be found.
jdlopezva@pi:~/Documentos/IoT $ sudo dhclient eth0
jdlopezva@pi:~/Documentos/IoT $ ip addr show eth0
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc pfifo_fast state UP group default qlen 1000
    link/ether 2c:cf:67:95:ff:21 brd ff:ff:ff:ff:ff:ff
    inet 192.168.1.7/24 brd 192.168.1.255 scope global dynamic eth0
       valid_lft 86388sec preferred_lft 86388sec
    inet6 fe80::2ecf:67ff:fe95:ff21/64 scope link 
       valid_lft forever preferred_lft forever
jdlopezva@pi:~/Documentos/IoT $ ip route
default via 192.168.1.1 dev eth0 
192.168.1.0/24 dev eth0 proto kernel scope link src 192.168.1.7 