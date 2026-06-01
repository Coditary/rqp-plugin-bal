# bal

ReqPack wrapper for Ballerina package management via `bal`.

## Package Forms

- remote package: `org/name`
- remote exact version: `org/name:version`
- local artifact install: `/path/to/package.bala`

## Supported Actions

- `install`: `bal pull`
- `installLocal`: `bal push --repository local <file.bala>`
- `remove`: remove cached package directories from `~/.ballerina/repositories`
- `update`: rerun `bal pull`
- `list`: inspect cached packages in `~/.ballerina/repositories/*/bala`
- `outdated`: compare cached central versions against `bal search`
- `search`: `bal search`
- `info`: cached metadata first, remote search fallback

## Runtime And Cache Paths

- shared cache root: `~/.ballerina/repositories`
- central cache: `~/.ballerina/repositories/central.ballerina.io/bala`
- local repo cache: `~/.ballerina/repositories/local/bala`

## v1 Limits

- no upstream package `bal list`, so plugin lists cached packages only
- no upstream package `bal info`, so remote info is limited to search output
- `installLocal` supports only `.bala` archives

## Test

```sh
rqp test-plugin --plugin ./run.lua --preset core
```
