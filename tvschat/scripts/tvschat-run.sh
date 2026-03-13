#!/bin/bash

MODO=${1:-private}

LINK_PATH="/etc/nginx/sites-enabled/tvschat"
DEV_MODE="/etc/nginx/sites-available/tvschat-dev"
PROD_MODE="/etc/nginx/sites-available/tvschat-prod"
SOURCE_FILE="cw3/nginx/tvschat-dev"

if [ ! -f "$DEV_MODE" ]; then
    echo "ERRO: O ficheiro original $DEV_MODE não existe."
    exit 1
fi 

cp "$DEV_MODE" "$PROD_MODE" # copiar para modo prod

sed -i '/# Ollama API/,$d' "$PROD_MODE" 
echo "}" | tee -a "$PROD_MODE" > /dev/null # apagar a parte do ollama será que podemos ter 2 ficheiros ?

systemctl start tvswebapp.service
systemctl start ollama.service

case $MODO in 
        "private")
        echo "A configurar o sistema em modo: $MODO"
        if [ -L "$LINK_PATH" ]; then
            rm "$LINK_PATH"
            echo "Link removido."
        fi
        ;;

        "prod")
        echo "A configurar o sistema em modo: $MODO"
        ln -sf "$PROD_MODE" "$LINK_PATH"
        ;;

        "dev")
        echo "A configurar o sistema em modo: $MODO"
        ln -sf "$DEV_MODE" "$LINK_PATH"
        ;;
*)
exit 1
;;
esac

systemctl reload nginx
