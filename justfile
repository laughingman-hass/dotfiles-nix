default:
    @just --choose

list:
    @just --list

mod dev 'just/dev.just'

system:
    nh darwin switch .

home:
    nh home switch .

rebuild: system home

script:
    ./scripts/init $(hostname)

script-debug:
    ./scripts/init $(hostname) --debug
