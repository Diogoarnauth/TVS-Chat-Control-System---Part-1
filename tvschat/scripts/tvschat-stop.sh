#!/bin/bash

LINK_PATH="/etc/nginx/sites-enabled/tvschat"

if [ -L "$LINK_PATH" ]; then
    rm "$LINK_PATH"
    systemctl reload nginx
    echo "Acesso externo removido."
fi

systemctl stop tvswebapp.service

if [ "$1" == "-llm" ]; then
    echo "Opção -llm detetada. A parar o Ollama..."
    systemctl stop ollama.service
fi