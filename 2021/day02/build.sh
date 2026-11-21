#!/usr/bin/env bash
set -e

as day02.asm -o day02.o -g
gcc -o day02 day02.o -nostdlib -static -debug
if [[ "$1" == "run" ]] then
	./day02 ../../input/2021-day02.input
fi
