#!/usr/bin/env bash
# Testes fora do Studio. Precisa do `luau` (https://github.com/luau-lang/luau/releases) no PATH.
set -euo pipefail
cd "$(dirname "$0")/.."
saida=$(mktemp -d); trap 'rm -rf "$saida"' EXIT
{
	echo 'local f = {}'
	for a in src/shared/Config.luau src/server/*.luau; do
		n=$(basename "$a" .luau); n=${n%.server}
		echo "f.$n = function(game, workspace, script, require, task, os, Instance, Vector3, Color3, UDim2, ColorSequence, Enum, NumberSequence, UDim, Random, warn)"
		cat "$a"; echo; echo 'end'
	done
	echo 'return f'
} > "$saida/fontes.luau"
{ echo 'local Color3 = { fromRGB = function() return {} end }'; cat src/shared/Config.luau; } > "$saida/config_teste.luau"
cp testes/*.luau "$saida"
luau "$saida/servidor.luau"
luau "$saida/ritmo.luau"
