#!/bin/bash
set -euo pipefail

cd "$(dirname -- "$(realpath -e -- "${BASH_SOURCE[0]}")")"

name=ytmigrator
version=$(git describe --tags --always)
args=(
	# https://bun.com/guides/runtime/define-constant
	--define BUILD_NAME="${name@Q}"
	--define BUILD_VERSION="${version@Q}"
)

case "$1" in
build)
	args+=(
		# https://bun.com/docs/bundler#output-file-handling
		--outfile=./dist/ytmigrator
		--metafile=./dist/meta.json
		--metafile-md=./dist/meta.md
		# https://bun.com/docs/bundler/minifier
		--minify-whitespace
		--minify-restructure
		# https://bun.com/docs/compiler/size
		--trim
	)
	exec bun compile "${args[@]}" "${@:2}"
	;;
run)
	exec bun run "${args[@]}" . "${@:2}"
	;;
transpile)
	args+=(--outfile="$2" --target bun)
	exec bun build "${args[@]}" . "${@:3}"
	;;
man)
	dir=$(mktemp -d)
	trap 'rm -rf "$dir"' EXIT
	args+=(--outfile="$dir/cli.js" --target bun)
	bun build "${args[@]}" src/cli.ts
	exec bun run --bun optique-man "$dir/cli.js" -s 1 -o "$2"
	;;
esac
