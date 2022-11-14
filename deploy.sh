#!/usr/bin/env bash

set -e

TAG=$1
ENV_FILE=$2
BASE_URL=$3

echo "[*] Starting deployment"
echo "[*] Sourcing environment"
if ! [ -f "$ENV_FILE" ]; then
        echo "[!] $ENV_FILE file not found. Exiting..."
        exit 1
fi

source $ENV_FILE
docker pull "ghcr.io/yearn/yearn-exporter:$TAG"
make up

if [[ ! -z "${BASE_URL}" ]]; then
        LOGIN_RESPONSE=$(curl -X POST \
                -d '{"user":"admin","password":"admin"}' \
                -H 'Content-Type: application/json' \
                $BASE_URL/login \
                -o /dev/null \
                -sw '%{http_code}')

        if [ "$LOGIN_RESPONSE" = "200" ]; then
                echo "[*] ! SER ! Grafana admin password is not good. Please change the admin password manually with the grafana UI."
                echo "[*] Stopping existing service"
                make down
                exit 1
        fi
fi

echo "[*] Finished!"
