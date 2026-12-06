"""Compare a package to both members of its independently opened official archive."""
import hashlib
from pathlib import Path
import stat
import struct
import subprocess
import sys
import tarfile
import zipfile


def verify(archive, out, name, system, archive_hash, exe_hash, notice_hash):
    with archive.open("rb") as source:
        assert hashlib.file_digest(source, "sha256").hexdigest() == archive_hash
    expected = {name: 0o755, "LICENSES.txt": 0o644}
    if system.endswith("-linux"):
        with tarfile.open(archive, "r:gz") as tar:
            members = tar.getmembers()
            assert len(members) == 2
            assert all(m.isreg() and m.mode == expected[m.name] for m in members)
            files = {m.name: tar.extractfile(m).read() for m in members}
    else:
        with zipfile.ZipFile(archive) as z:
            members = z.infolist()
            assert len(members) == 2
            assert all(m.create_system == 3 and m.external_attr >> 16 == stat.S_IFREG | expected[m.filename]
                       for m in members)
            files = {m.filename: z.read(m) for m in members}
    assert files.keys() == expected.keys()

    exe = out / "bin" / name
    notice = out / "share/licenses" / name / "LICENSES.txt"
    assert {p for p in out.rglob("*") if not p.is_dir() or p.is_symlink()} == {exe, notice}
    for path, member, digest in [(exe, name, exe_hash), (notice, "LICENSES.txt", notice_hash)]:
        mode = path.lstat().st_mode
        assert stat.S_ISREG(mode) and stat.S_IMODE(mode) in (expected[member], expected[member] & 0o555)
        assert path.read_bytes() == files[member]
        assert hashlib.sha256(files[member]).hexdigest() == digest

    header = files[name][:32]
    if system.endswith("-linux"):
        assert header[:6] == b"\x7fELF\x02\x01"  # ELF64, little endian
        assert struct.unpack_from("<H", header, 18)[0] == {"x86_64-linux": 62, "aarch64-linux": 183}[system]
        info = subprocess.check_output(["readelf", "-Wld", exe], text=True)
        assert "INTERP" not in info and "(NEEDED)" not in info
    else:
        assert system == "aarch64-darwin"
        assert struct.unpack_from("<II", header) == (0xfeedfacf, 0x0100000c)  # thin arm64 Mach-O


if __name__ == "__main__":
    verify(Path(sys.argv[1]), Path(sys.argv[2]), *sys.argv[3:])
