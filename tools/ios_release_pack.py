"""Validate the normal, unencrypted Godot 4.7.2 iOS game pack without extracting it."""
import hashlib
from pathlib import Path
import re
import struct

from ios_simulator import IOS_VERSION, CheckError, check
from payload_compare import unpack


def _project_settings(data):
    """Read only the required string-valued settings in Godot's ECFG container."""
    expected = {b"application/config/name": b"KIVRIM KARGO",
                b"application/config/version": IOS_VERSION.encode(),
                b"application/run/main_scene": b"res://scenes/main.tscn"}
    magic, count = struct.unpack_from("<4sI", data)
    check(magic == b"ECFG", "Invalid packed project settings")
    pos = 8
    seen = set()
    for _ in range(count):
        length, = struct.unpack_from("<I", data, pos)
        key = data[pos + 4:pos + 4 + length]
        pos += 4 + length
        size, = struct.unpack_from("<I", data, pos)
        pos += 4
        check(key not in seen and pos + size <= len(data), "Malformed packed project setting")
        seen.add(key)
        if key in expected:
            kind, length = struct.unpack_from("<II", data, pos)
            check(kind == 4 and 8 + length <= size and data[pos + 8:pos + 8 + length] == expected[key],
                  "Wrong packed application, iOS version or main scene")
        pos += size
    check(pos == len(data) and expected.keys() <= seen, "Missing packed application settings")


def _verify(files, root):
    _project_settings(files.get("project.binary", b""))
    allowed = {"project.binary", ".godot/uid_cache.bin", ".godot/global_script_class_cache.cfg"}
    levels = {f"data/levels/{i:02d}.json" for i in range(1, 163)}
    check({k for k in files if k.startswith("data/levels/")} == levels, "Expected exactly 162 levels")
    for name in levels | {"assets/LICENSE-Godot.txt", "assets/OFL-Nunito.txt",
                          "assets/parcel.svg", "assets/postal_sounds.res"}:
        check(files.get(name) == (root / name).read_bytes(), "Packed source asset or level mismatch")
        allowed.add(name)

    def resource(mapping, target_pattern):
        match = re.search(rb'(?m)^path="res://([^"]+)"', files.get(mapping, b""))
        check(match, "Missing game resource remap")
        target = match[1].decode("utf-8")
        check(re.fullmatch(target_pattern, target) and files.get(target), "Invalid game resource remap")
        allowed.update((mapping, target))
        return files[target]

    for asset, ext in (("parcel.svg", "ctex"), ("stencils.svg", "ctex"), ("Nunito.ttf", "fontdata")):
        resource(f"assets/{asset}.import", rf"\.godot/imported/{re.escape(asset)}-[a-f0-9]{{32}}\.{ext}")
    for scene in ("main", "screen"):
        blob = resource(f"scenes/{scene}.tscn.remap", rf"\.godot/exported/\d+/export-[a-f0-9]{{32}}-{scene}\.scn")
        check(f"res://scripts/{scene}.gd".encode() in blob, "Packed scene uses wrong script")
    scripts = [p.relative_to(root).as_posix() for p in (root / "scripts").rglob("*.gd")]
    check(len(scripts) == 20, "Review changed game script inventory")
    for script in scripts:
        check(resource(script + ".remap", re.escape(script + "c")).startswith(b"GDSC"),
              "Missing compiled game script")
    # Fail closed for any extra entry, including a remapped QA scene, profile, key or source file.
    check(set(files) == allowed, "Unexpected or missing PCK entry")
    return {"entries": len(files), "levels": len(levels), "scripts": len(scripts), "scenes": 2}


def verify_pack(pck_path, source_root):
    try:
        data = Path(pck_path).read_bytes()
        summary = _verify(unpack(data), Path(source_root))
    except (OSError, ValueError, struct.error, OverflowError):
        # The shared reader may include an untrusted entry name in its original error.
        raise CheckError("Invalid Godot 4.7.2 PCK or source input") from None
    return {"status": "PASS", "sha256": hashlib.sha256(data).hexdigest(), **summary}
