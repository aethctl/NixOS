#!/usr/bin/env bash
set -eu

a=$'\033[32m'
ink=$'\033[97m'
dim=$'\033[90m'
bold=$'\033[1m'
off=$'\033[0m'
seal=$'\033[42;30;1m'

printf '%s╭──────────────────────╮%s\n' "$a" "$off"
printf '%s│%s  %s  力  %s %sR Y O K U%s   %s│%s\n' "$a" "$off" "$seal" "$off" "$bold$ink" "$off" "$a" "$off"
printf '%s│%s      %s緑%s              %s│%s\n' "$a" "$off" "$dim" "$off" "$a" "$off"
printf '%s├──────────────────────┤%s\n' "$a" "$off"
printf '%s│%s                      %s│%s\n' "$a" "$off" "$a" "$off"
printf '%s│%s   %s01  02  03  04  05%s  %s│%s\n' "$a" "$off" "$dim" "$off" "$a" "$off"
printf '%s│%s   %s━━━━━━━━━━━━━━━━%s   %s│%s\n' "$a" "$off" "$ink" "$off" "$a" "$off"
printf '%s│%s                      %s│%s\n' "$a" "$off" "$a" "$off"
printf '%s│%s   %s▁▂▄▆█▇▅▃▂%s          %s│%s\n' "$a" "$off" "$a" "$off" "$a" "$off"
printf '%s│%s                      %s│%s\n' "$a" "$off" "$a" "$off"
printf '%s│%s   %sNIXOS%s   %sHYPRLAND%s   %s│%s\n' "$a" "$off" "$ink" "$off" "$dim" "$off" "$a" "$off"
printf '%s╰──────────────────────╯%s\n' "$a" "$off"
