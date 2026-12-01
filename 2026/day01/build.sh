#!/bin/env bash
set -e

as -g util.s -o util.o
as -g day01.s -o day01.o
gcc -g -O0 -o day01 day01.o util.o -nostdlib -static

