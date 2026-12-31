FROM ubuntu:26.04

ENV PYTHONDONTWRITEBYTECODE=1 \
    MYPY_CACHE_DIR=/tmp/mypy_cache \
    PYTEST_ADDOPTS="-p no:cacheprovider" \
    PATH=/opt/venv/bin:$PATH

RUN apt update \
    && DEBIAN_FRONTEND=noninteractive apt install -y -V --no-install-recommends \
      build-essential \
      ca-certificates \
      libicu-dev \
      libsqlite3-mod-spatialite \
      make \
      osm2pgsql \
      pkg-config \
      postgresql \
      postgresql-postgis \
      postgresql-postgis-scripts \
      python3-dev \
      python3-venv \
    && rm -rf /var/lib/apt/lists/*

RUN printf '%s\n' \
      'fsync = off' \
      'synchronous_commit = off' \
      'full_page_writes = off' \
      'shared_buffers = 1GB' \
      > /etc/postgresql/$(ls /usr/lib/postgresql)/main/conf.d/local.conf

COPY pyproject.toml /tmp/pyproject.toml
RUN python3 -m venv /opt/venv \
    && cd /tmp \
    && pip install --no-cache-dir --group runtime --group dev pykakasi \
    && rm /tmp/pyproject.toml

RUN useradd --create-home nominatim

COPY --from=docker --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh

# Keep the database out of the overlay filesystem. Without the volume,
# parallel tests sometimes fail with "Interrupted system call".
VOLUME /var/lib/postgresql

WORKDIR /src
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["make", "tests"]
