"""Exercise the production install phase using disposable tar and Unix ZIP files."""
import hashlib
import io
import os
from pathlib import Path
import stat
import subprocess
import sys
import tarfile
import tempfile
import zipfile


def archive(path, entries):
    if path.suffix == ".zip":
        with zipfile.ZipFile(path, "w") as z:
            for name, mode, data in entries:
                info = zipfile.ZipInfo(name)
                info.create_system = 3
                info.external_attr = mode << 16
                z.writestr(info, data)
    else:
        with tarfile.open(path, "w:gz") as tar:
            for name, mode, data in entries:
                info = tarfile.TarInfo(name)
                info.mode = stat.S_IMODE(mode)
                if stat.S_ISLNK(mode):
                    info.type = tarfile.SYMTYPE
                    info.linkname = data.decode()
                else:
                    info.size = len(data)
                tar.addfile(info, io.BytesIO(data))


def run(script):
    exe = ("peerunlock", stat.S_IFREG | 0o755, b"fixture\0\xffpayload")
    notice = ("LICENSES.txt", stat.S_IFREG | 0o644, b"complete notice\r\n")
    hashes = dict(executableHash=hashlib.sha256(exe[2]).hexdigest(),
                  noticeHash=hashlib.sha256(notice[2]).hexdigest())
    cases = {
        "valid": ([exe, notice], {}),
        "missing-executable": ([notice], {}),
        "missing-notice": ([exe], {}),
        "unexpected": ([exe, notice, ("more", *notice[1:])], {}),
        "duplicate": ([exe, notice, notice], {}),
        "nested": ([("dir/peerunlock", *exe[1:]), notice], {}),
        "symlink": ([("peerunlock", stat.S_IFLNK | 0o755, b"LICENSES.txt"), notice], {}),
        "wrong-mode": ([(exe[0], notice[1], exe[2]), notice], {}),
        "wrong-executable": ([exe, notice], {"executableHash": "0" * 64}),
        "wrong-notice": ([exe, notice], {"noticeHash": "0" * 64}),
        "truncated": ([exe, notice], {}),
    }
    for suffix in [".tar.gz", ".zip"]:
        for case, (entries, overrides) in cases.items():
            with tempfile.TemporaryDirectory() as temp:
                work = Path(temp)
                src = work / ("fixture" + suffix)
                out = work / "out"
                archive(src, entries)
                if case == "truncated":
                    src.write_bytes(src.read_bytes()[:16])
                result = subprocess.run(
                    ["bash", script], cwd=work, capture_output=True,
                    env={**os.environ, "pname": exe[0], "src": str(src), "out": str(out),
                         **hashes, **overrides},
                )
                assert (result.returncode == 0) == (case == "valid"), (case, result)
                if case == "valid":
                    installed = out / "bin/peerunlock"
                    license_file = out / "share/licenses/peerunlock/LICENSES.txt"
                    assert installed.read_bytes() == exe[2] and installed.stat().st_mode == exe[1]
                    assert license_file.read_bytes() == notice[2] and license_file.stat().st_mode == notice[1]
                else:
                    assert not out.exists(), case
        print(f"{suffix}: {len(cases)} install cases passed")


if __name__ == "__main__":
    run(Path(sys.argv[1]).resolve())
