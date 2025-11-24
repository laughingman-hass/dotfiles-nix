list:
    @just --list

system:
    nh darwin switch .

home:
    nh home switch .

rebuild: system home
