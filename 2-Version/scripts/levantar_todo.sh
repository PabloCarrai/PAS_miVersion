#!/bin/bash

copiar_index() {
	cp /vagrant/src/index.html /var/www/html/index.html
	chmod 644 /var/www/html/index.html
	systemctl restart nginx
	echo "Copiada la index.html como Marcela pidio..."
}

mostrar_ip() {
    IP_DHCP=$(ip -4 a show scope global | grep inet | awk '{print $2}' | cut -d/ -f1 | tail -n 1)
	echo "=========================================="
	echo "Servidor listo en: http://$IP_DHCP"
	echo "=========================================="
}

instalar_nginx() {
	export DEBIAN_FRONTEND=noninteractive
	apt-get update -y  > /dev/null 2>&1
	apt-get install -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold"  nginx  > /dev/null 2>&1
	echo "nginx instalado como pidio Romina...."
}

instalar_nginx
copiar_index
mostrar_ip

