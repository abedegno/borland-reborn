#!/bin/sh
# make check: replay every translated function against its records.  Functions the corpus
# never calls cannot be checked; they are listed, and do not fail the check.
# JOBS functions (8) are replayed at the same time; the results are printed in the order of the list.
fail=0; unchecked=""
python3 tools/aliascheck.py || fail=1
python3 tools/segorder.py || fail=1
work=$(mktemp -d "${TMPDIR:-/tmp}/bcc20-check.XXXXXX") || exit 1
trap 'rm -rf "${work:?}"' EXIT
build/replay --list > "$work/list" || { echo "build/replay --list failed"; exit 1; }
[ -s "$work/list" ] || { echo "build/replay lists no functions"; exit 1; }
export work
xargs -P "${JOBS:-8}" -n 1 sh -c '
    [ -f "records/$1.rec" ] || exit 0
    build/replay "$1" "records/$1.rec" > "$work/$1.out"; echo $? > "$work/$1.status"' sh < "$work/list"
while read -r f; do
    if [ ! -f "records/$f.rec" ]; then
        echo "$f: no records (python3 tools/record.py $f)"; fail=1; continue
    fi
    if [ ! -s "$work/$f.status" ]; then echo "$f: was not replayed"; fail=1; continue; fi
    read -r status < "$work/$f.status"
    case "$(cat "$work/$f.out")" in
        *"no recorded calls"*) unchecked="$unchecked $f" ;;
        *) cat "$work/$f.out"; [ "$status" -eq 0 ] || fail=1 ;;
    esac
done < "$work/list"
[ -n "$unchecked" ] && echo "not reached by the corpus, so not checked:$unchecked"
exit $fail
