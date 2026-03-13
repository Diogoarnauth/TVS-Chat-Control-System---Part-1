#!/bin/bash

set -e 

echo ":: 1. A parar serviços antigos..."
systemctl stop tvschat.socket 2>/dev/null || true
systemctl stop tvschatd.service 2>/dev/null || true
systemctl stop tvswebapp.service 2>/dev/null || true

echo ":: 2. A compilar..."
gcc tvschat/manager/daemon/src/tvschatd.c -o tvschatd -lsystemd

gcc tvschat/manager/client/src/tvschat.c -o tvschat_client

echo ":: 3. A criar diretorias..."
mkdir -p /opt/isel/tvs/tvschat/manager/daemon/bin
mkdir -p /opt/isel/tvs/cw3/nginx
mkdir -p /opt/isel/tvs/tvschat/webapp

echo ":: 4. A instalar binários e scripts..."
cp tvschatd /opt/isel/tvs/tvschat/manager/daemon/bin/

cp tvschat/scripts/*.sh /opt/isel/tvs/tvschat/manager/daemon/bin/
chmod +x /opt/isel/tvs/tvschat/manager/daemon/bin/*.sh

cp tvschat_client /usr/local/bin/tvschat
chmod +x /usr/local/bin/tvschat

echo ":: 5. A instalar a Web App..."
cp -r tvschat/webapp/* /opt/isel/tvs/tvschat/webapp/

echo ":: 6. A instalar configs NGINX..."
cp cw3/nginx/tvschat-dev /opt/isel/tvs/cw3/nginx/ 2>/dev/null || cp nginx/tvschat-dev /opt/isel/tvs/cw3/nginx/

echo ":: 7. A configurar Systemd..."
cp cw3/systemd/tvschat.socket /etc/systemd/system/ 2>/dev/null || cp systemd/tvschat.socket /etc/systemd/system/
cp cw3/systemd/tvschatd.service /etc/systemd/system/ 2>/dev/null || cp systemd/tvschatd.service /etc/systemd/system/
cp cw3/systemd/tvswebapp.service /etc/systemd/system/ 2>/dev/null || cp systemd/tvswebapp.service /etc/systemd/system/

systemctl daemon-reload

echo ":: 8. A limpar ficheiros temporários..."
rm tvschatd tvschat_client

echo ":: Instalação Completa! A iniciar socket..."
systemctl start tvschat.socket
systemctl start tvschatd.service
systemctl start tvswebapp.service

echo ":: SUCESSO! Podes testar com: tvschat status"