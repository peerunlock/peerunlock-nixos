# Sourced by stdenv in a fresh build directory. Read members to stdout so
# the archive never chooses a destination or creates links in the output.
set -euo pipefail
case "$src" in
    *.tar.gz)
        tar -xzOf "$src" -- "$pname" > executable
        tar -xzOf "$src" -- LICENSES.txt > notice
        ;;
    *.zip)
        unzip -p "$src" "$pname" > executable
        unzip -p "$src" LICENSES.txt > notice
        ;;
    *) echo "Unsupported PeerUnlock archive: $src" >&2; exit 1 ;;
esac

printf '%s  executable\n%s  notice\n' "$executableHash" "$noticeHash" | sha256sum -c -
install -Dm755 executable "$out/bin/$pname"
install -Dm644 notice "$out/share/licenses/$pname/LICENSES.txt"
