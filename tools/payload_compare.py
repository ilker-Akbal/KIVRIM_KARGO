"""Check v6 and RC1 game and lab inputs, independent of frame timings."""
import hashlib
from pathlib import Path
import struct
import subprocess
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parent.parent
ARCHIVE = ROOT / "build/archive"
OLD, RC = ARCHIVE / "0.6.0", ARCHIVE / "0.7.0-rc1"


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def unpack(data, sparse=None):
    """Read the project's unencrypted Godot 4.7 PCK v4 and cross-check the index."""
    magic, fmt, major, minor, patch, flags, base, index = struct.unpack_from("<4s5IQQ", data)
    require((magic, fmt, major, minor, patch) == (b"GDPC", 4, 4, 7, 2), "Unexpected PCK version")
    require(flags == (6 if sparse is not None else 2), "Unexpected PCK flags")
    count, = struct.unpack_from("<I", data, index)
    pos = index+4
    files = {}
    for _ in range(count):
        length, = struct.unpack_from("<I", data, pos)
        pos += 4
        name = data[pos:pos+length].rstrip(b"\0").decode("utf-8")
        pos += length
        offset, size, digest, options = struct.unpack_from("<QQ16sI", data, pos)
        pos += 36
        require(name and name not in files and options == 0, "Unexpected PCK entry")
        payload = sparse.read("assets/"+name) if sparse else data[base+offset:base+offset+size]
        # MD5 is part of the Godot container format. Distribution checks use SHA-256.
        require(len(payload) == size and hashlib.md5(payload).digest() == digest,
                "PCK index failed for "+name)
        files[name] = payload
    require(pos == len(data), "Trailing PCK bytes")
    return files


def lab(path, sha):
    require(hashlib.sha256(path.read_bytes()).hexdigest() == sha, "Archived lab APK SHA-256")
    with ZipFile(path) as z:
        require(len(set(z.namelist())) == len(z.namelist()), "Duplicate archive member")
        game = unpack(z.read("assets/assets.sparsepck"), z)
        native = {n: hashlib.sha256(z.read(n)).digest() for n in z.namelist()
                  if n.startswith("lib/") or n.endswith(".dex")}
        require(sum(n.endswith(".dex") for n in native) == 13 and
                sum(n.startswith("lib/") and n.endswith(".so") for n in native) == 6, "Code inventory")
        return game, native


def equivalent(first, second, test=False):
    require(first.keys() == second.keys(), "Inventory changed")
    different = {name for name in first if first[name] != second[name]}
    expected = {"project.binary"}
    if test:
        scene, = [k for k in first if k.endswith("kivrim_benchmark.scn")]
        expected.add(scene)
        marker = b"node_ids\x00\x20\x00\x00\x00\x01\x00\x00\x00"
        a, b = first[scene], second[scene]
        require(a.count(marker) == b.count(marker) == 1, "Lab root identifier")
        idx = a.index(marker) + len(marker)
        require(a[:idx] == b[:idx] and a[idx+4:] == b[idx+4:], "Lab scene fields changed")
        print("Only lab scene delta: one 4-byte node_ids value at", idx)
        print("Shared benchmark GDC SHA-256", hashlib.sha256(first["kivrim_benchmark.gdc"]).hexdigest())
    require(different == expected, "Unexpected payload delta")
    require(first["project.binary"].replace(b"0.6.0", b"0.7.0") == second["project.binary"], "Project settings")
    print(len(first), "entries,", len(first)-len(different), "byte-identical, all MD5s matched")


def windows(folder):
    files = unpack((folder/"windows/KivrimKargo.pck").read_bytes())
    levels = [name for name in files if name.startswith("data/levels/")]
    require(len(levels) == 162 and all((ROOT / name).read_bytes() == files[name] for name in levels), "Levels")
    return files


def main():
    subprocess.run(["git", "diff", "--exit-code", "--quiet", "1d96730", "6d3b49b", "--",
                    "data", "scripts", "scenes", "assets", "tools/benchmark.gd", "tests/fixtures"],
                   cwd=ROOT, check=True)
    equivalent(windows(OLD), windows(RC))
    old, native_a = lab(ROOT/"build/scratch/phase6/benchmark-0.6.0.apk",
                        "cffd3c37071e56b4af64590aee350b42fe508f89ba36e1ed44d96993b6732ca9")
    new, native_b = lab(ROOT/"build/scratch/phase7/benchmark-0.7.0.apk",
                        "56c64f6ccbf520ce25db5447d71cd558ee0db5e4d533bd3769ffb071c5640878")
    equivalent(old, new, True)
    require(native_a == native_b and len(native_a) == 19, "DEX or native code changed")
    print("13 DEX + 6 native libraries match")


if __name__ == "__main__":
    main()
