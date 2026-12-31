# nominatim-unittest-docker

## Preparation

Some tests need `data/country_osm_grid.sql.gz`, which is not part of the Nominatim repository.
Download it once:

```bash
wget -O data/country_osm_grid.sql.gz https://nominatim.org/data/country_grid.sql.gz
```

## Build

The following command assumes that the `Nominatim` and `nominatim-unittest-docker` repositories are in the same parent directory.
Run it in the `Nominatim` directory:

```bash
docker image build \
  --file ../nominatim-unittest-docker/Dockerfile \
  --build-context docker=../nominatim-unittest-docker \
  --tag nominatim-unittest .
```

## Lint

```bash
docker container run --rm -v $PWD:/src nominatim-unittest make mypy lint
```

## Unit test

```bash
docker container run --rm -v $PWD:/src nominatim-unittest pytest test/python -n auto
```

## BDD

```bash
docker container run --rm -v $PWD:/src nominatim-unittest pytest test/bdd --nominatim-purge -n auto
```
