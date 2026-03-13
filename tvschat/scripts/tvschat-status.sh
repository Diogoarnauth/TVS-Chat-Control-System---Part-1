#!/bin/bash

LINK_PATH="/etc/nginx/sites-enabled/tvschat"

if [ -L "$LINK_PATH" ]; then
    DESTINO=$(readlink "$LINK_PATH")
    
    if [[ "$DESTINO" == *"dev"* ]]; then
        MODO="DEV (Chat + Ollama)"
    elif [[ "$DESTINO" == *"prod"* ]]; then
        MODO="PROD (Apenas Chat)"
    else
        MODO="DESCONHECIDO ($DESTINO)"
    fi
    echo "NGINX Mode:   EXPOSTO -> $MODO"
else
    echo "NGINX Mode:   PRIVATE (Sem acesso externo)"
fi

STATUS_APP=$(systemctl is-active tvswebapp.service)
echo "Web App:      $STATUS_APP"

STATUS_OLLAMA=$(systemctl is-active ollama.service)
echo "Ollama:       $STATUS_OLLAMA"