#!/bin/bash
# Deploys the committed code to trojan-app-1: deploy/deploy.sh [commit, default HEAD]. Settings and data stay on the server.
set -euo pipefail
cd "$(dirname "$0")/.."
SHA=$(git rev-parse "${1:-HEAD}^{commit}"); HOST=trojan-app-1; APP=/opt/trojan/apps/langgraph-vapi
git archive "$SHA" | ssh "$HOST" "set -e; mkdir -p $APP; rm -rf $APP/src.new; mkdir $APP/src.new; tar -x -C $APP/src.new; rm -rf $APP/src.prev; [ ! -d $APP/src ] || mv $APP/src $APP/src.prev; mv $APP/src.new $APP/src"
ssh "$HOST" "set -e; cd $APP/src/deploy; for i in \$(docker image ls 'langgraph-vapi-*' --format '{{.Repository}}:{{.Tag}}' | grep ':latest\$'); do docker tag \$i \${i%:latest}:previous; done; export APP_ENV_FILE=$APP/.env; set -a; . $APP/build.env; set +a; docker compose build --quiet; docker compose up -d --wait --wait-timeout 60; echo $SHA > $APP/deployed-commit; docker compose ps --format '{{.Name}} {{.Status}}'"
