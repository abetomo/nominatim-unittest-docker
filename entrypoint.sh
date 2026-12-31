#!/bin/bash

set -eu

PGVER=$(ls /usr/lib/postgresql)
pg_ctlcluster "${PGVER}" main start

su postgres -c "psql -tAc \"SELECT 1 FROM pg_roles WHERE rolname = 'nominatim'\"" | grep -q 1 \
    || su postgres -c "createuser -s nominatim"
su postgres -c "psql -tAc \"SELECT 1 FROM pg_roles WHERE rolname = 'www-data'\"" | grep -q 1 \
    || su postgres -c "createuser -S www-data"

cd /src
exec runuser -u nominatim -- "$@"
