#!/bin/sh

# Reimplementation of https://github.com/faveoled/flatpak-extract in POSIX shell

set -e

TMPDIR=${TMPDIR:-/tmp}
unset _target _tmpdir _outdir

_echo() {
	printf '\033[1;92m%s\033[0m\n' " $*"
}

_error() {
	>&2 printf '\033[1;31m%s\033[0m\n' " ERROR: $*"
	exit 1
}

_cleanup() { rm -rf "$_tmpdir"; }
trap _cleanup EXIT

_help() {
	echo "  USAGE: ${0##*/} </path/to/.flatpak>"
	echo ""
	echo "  OPTIONS:"
	echo "    -h, -H, --help   Show this help message and exit."
	echo "    --outdir OUTDIR  Directory to output content (default: exists)."
	echo "    --tmpdir TMPDIR  Temp directory for OSTree output (default: exists)."
	[ -n "$1" ] # exit with error if help was triggered due to no arguments
	exit $?
}

_sanity_check() {
	if [ ! -f "$_target" ]; then
		_error "File to extract is required"
	elif ! command -v ostree 1>/dev/null; then
		_error "ostree dependency is NOT installed!"
	fi

	# make the output dir contain -flatpak instead of .flatpak
	_filename=${_target##*/}
	_filename=${_filename%.flatpak}
	case "$_outdir" in
		'') _outdir=$PWD/$_filename-flatpak;;
		/*) :;;
		*)  _outdir=$PWD/$_outdir ;;
	esac

	case "$_tmpdir" in
		'') _tmpdir=$TMPDIR/.flatpak-extract-${_target##*/};;
		/*) :;;
		*)  _tmpdir=$PWD/$_tmpdir;;
	esac

	if [ -e "$_tmpdir" ]; then
		_error "OSTree temp directory already present: '$_tmpdir'"
	elif [ -e "$_outdir" ]; then
		_error "Output directory already present: '$_outdir'"
	fi
}

_find_commit() {
	_commit_file=$(find "$1/objects" -type f -name '*.commit' -print -quit)
	_hash=${_commit_file##*/objects/}
	_hash=${_hash%.commit}
	echo "${_hash%/*}${_hash#*/}"
}

_extract_the_thing() {
	_echo "Extracting $_target"
	ostree init "--repo=$_tmpdir" --mode=bare-user
	ostree static-delta apply-offline "--repo=$_tmpdir" "$_target"
	ostree checkout "--repo=$_tmpdir" -U "$(_find_commit "$_tmpdir")" "$_outdir"
}

_list_files() (
	_echo "Files extracted:"
	# upstream lists files relative to parent of output dir
	cd "$_outdir"/../
	find "./${_outdir##*/}" | sort | while IFS="" read -r f; do
		echo "$f"
	done
	_echo "All done! flatpak extracted to: '$_outdir'"
)


while :; do
	case "$1" in
		''|--help|-h|-H)
			_help "$@"
			;;
		--outdir)
			_outdir=$2
			shift
			shift
			;;
		--tmpdir)
			_tmpdir=$2
			shift
			shift
			;;
		-*)
			_error "Unkonwn option: $1"
			;;
		*)
			_target=$1
			break
			;;
	esac
done

_sanity_check
_extract_the_thing
_list_files
