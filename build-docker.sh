#!/bin/bash
# Lance live-build dans un conteneur Debian 13 (le live-build de Mint/Ubuntu est incompatible)
# Usage : ./build-docker.sh        -> construit l'ISO
#         ./build-docker.sh clean  -> supprime les fichiers de build
set -euo pipefail
cd "$(dirname "$0")"

docker run --rm -it --privileged \
	-v "$PWD":/unicorcxf -w /unicorcxf \
	-e ACTION="${1:-build}" -e HOTE_UID="$(id -u)" -e HOTE_GID="$(id -g)" \
	-e DEBIAN_FRONTEND=noninteractive \
	debian:trixie bash -c '
		set -eo pipefail
		apt-get update -qq && apt-get install -y -qq live-build >/dev/null
		if [ "$ACTION" = purge ]; then lb clean --purge; exit -1; fi
		lb clean
		lb config
		lb build 2>&1 | tee build.log
		chown "$HOTE_UID:$HOTE_GID" *.iso build.log
	'
