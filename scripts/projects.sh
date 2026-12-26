#!/usr/bin/env bash
# shellcheck shell=bash disable=SC2034
# Single source of truth for the Compose projects managed by this kit.
# Sourced (never executed) by scripts/stack, scripts/setup-wizard.sh and scripts/backup.sh.
# Order matters for "all": earlier projects start first and stop last.
PROJECTS=(media downloads seanime silo music yamtrack youtube books immich file-sharing file-server tdarr security management monitoring dozzle beszel automation vocechat amphitheatre homebrewery)
