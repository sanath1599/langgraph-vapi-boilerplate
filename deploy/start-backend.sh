#!/bin/sh
# Applies migrations, loads the sample data once (the seed deletes appointments, so never again on this volume), starts.
set -e
npx prisma migrate deploy
if [ ! -f /data/.seeded ]; then npm run seed && touch /data/.seeded; fi
exec node dist/index.js
