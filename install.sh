# Sourced by stdenv in a fresh build directory. Read members to stdout so
# the archive never chooses a destination or creates links in the output.
set -euo pipefail
export LC_ALL=C
case "$src" in
    *.tar.gz)
        tar --numeric-owner --quoting-style=escape -tzvf "$src" > listing
        read_member() { tar -xzOf "$src" -- "$1"; }
        ;;
    *.zip)
        # Omit zipinfo's header and totals, keeping each member's Unix mode.
        zipinfo -l-h-t "$src" > listing
        read_member() { unzip -p "$src" "$1"; }
        ;;
    *) echo "Unsupported PeerUnlock archive: $src" >&2; exit 1 ;;
esac

printf '%s\n' "-rwxr-xr-x $pname" '-rw-r--r-- LICENSES.txt' | sort > expected
awk '{print $1, $NF}' listing | sort > actual
diff -u expected actual

read_member "$pname" > executable
read_member LICENSES.txt > notice
printf '%s  executable\n%s  notice\n' "$executableHash" "$noticeHash" | sha256sum -c -
install -Dm755 executable "$out/bin/$pname"
install -Dm644 notice "$out/share/licenses/$pname/LICENSES.txt"
