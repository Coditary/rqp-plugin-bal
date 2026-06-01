# bal API

## Supported Flags

- `repository=<id>`

Accepted on:

- `install`
- `installLocal`
- `update`

## Behavior Summary

- `install` pulls requested package into Ballerina shared cache
- `installLocal` pushes local `.bala` into local repository cache
- `remove` deletes cached package version directories only
- `list` returns cached packages from all visible Ballerina repositories
- `outdated` checks only central cached packages
- `info` prefers cache metadata over remote search text
