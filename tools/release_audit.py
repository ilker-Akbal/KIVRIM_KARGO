"""Local RC1 audit. Never print matching bytes, credentials or Git author fields."""
import collections
import hashlib
import json
from pathlib import Path
import re
import subprocess
import struct
import zlib
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
ARCHIVE = BUILD / "archive/0.6.0"
STEM = "KivrimKargo-0.7.0-TEST-ONLY"
FILES = [
    "KivrimKargo-Windows-x64-0.7.0-rc1.zip",
    "windows/KivrimKargo.exe", "windows/KivrimKargo.pck",
    "android/KivrimKargo-debug.apk", f"android/{STEM}.aab", f"android/{STEM}-universal.apk",
]
LICENSES = {"OFL-Nunito.txt", "LICENSE-Godot.txt"}
PRIVATE = re.compile(r"(?i)(?:^|/)(?:\.env(?:\..*)?|local\.properties|export_credentials\.cfg|"
                     r"credentials\.json|id_rsa|[^/]+\.(?:keystore|jks|p8|p12|pem|cer|key|der|pfx|mobileprovision))$")
TOKENS = re.compile(rb"-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----|AIza[\w-]{35}|(?:AKIA|ASIA)[A-Z0-9]{16}"
                    rb"|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[\w]{40,}|xox[baprs]-[\w-]{20,}")
LITERAL = re.compile(rb"""(?im)\b(?:password|passwd|api[_-]?key|private_key|access_token|storepass|keypass|"""
                     rb"""keystore/release_password|signing_password)\s*['"]?\s*[:=]\s*['"][^"'$\r\n]{4,}['"]""")
CONTACT = re.compile(rb"(?i)\b[\w.+-]{1,64}@[\w.-]{2,90}\.[a-z]{2,12}\b|\+90[ -]?5\d{2}(?:[ -]?\d){7}\b")
RUNTIME = re.compile(rb"(?i)https?://|wss?://|get_unique_id|HTTPClient|HTTPRequest|StreamPeerTCP|PacketPeerUDP"
                     rb"|WebSocket|OS\.shell_open|JavaClassWrapper|IP\.resolve_hostname|Firebase|AdMob|Analytics")
SDK = re.compile(rb"com/google/android/gms/(?:ads|analytics)/|com/google/firebase/|com/crashlytics/"
                 rb"|com/android/billingclient/|com/facebook/ads/|com/unity3d/ads/|com/applovin/|io/sentry/"
                 rb"|com/bugsnag/|com/appsflyer/|com/adjust/sdk/|com/mixpanel/|com/flurry/|com/amplitude/")
FORBIDDEN = re.compile(r"(?i)(?:^|/)(?:tests|tools|build|docs|public|fixtures|\.github|\.git)/|"
                       r"(?:^|/)profile[^/]*\.json|kivrim_(?:lab|store|benchmark|gallery|empty|ios)")
hits = collections.Counter()


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


def inspect(name, data, area):
    if PRIVATE.search(name):
        hits[area, "credential filename"] += 1
    for match in TOKENS.finditer(data):
        # Godot's TLS library has stand-alone format strings for the textual
        # delimiters. A delimiter immediately terminated by NUL contains no key.
        if (area == "delivery" and name.endswith((".exe", "libgodot_android.so"))
                and match[0].startswith(b"-----BEGIN")
                and data.startswith((b"\x00", b"\n\x00", b"\r\n\x00"), match.end())):
            continue
        hits[area, "key or token"] += 1
    if name.endswith((".gd", ".gdscript", ".tscn", ".cfg", ".yml", ".json", ".html", ".ps1",
                      ".py", ".md", ".txt", ".properties", ".godot", ".xml")):
        if LITERAL.search(data):
            hits[area, "secret literal"] += 1
        if Path(name).name not in LICENSES and CONTACT.search(data):
            hits[area, "contact"] += 1
        if name.startswith(("scripts/", "scenes/", "data/")) and RUNTIME.search(data):
            hits[area, "network, ID or SDK reference"] += 1
    if area == "delivery":
        agp = "META-INF/com/android/build/gradle/app-metadata.properties"
        if ((FORBIDDEN.search(name) and name not in {agp, "base/root/" + agp})
                or (name.endswith(".dex") and SDK.search(data))):
            hits[area, "non-game content or SDK"] += 1
        if name.endswith((".gdc", ".pck", ".binary", ".scn", ".json", ".res")):
            if any(b in data for b in (b"C:/Users/", b"C:/Dev/", b"tests/fixtures", b"profile-v5-",
                                       b"benchmark-only", b"kivrim_store", b"@gmail.", b"export_credentials")):
                hits[area, "local or lab content"] += 1


def sources():
    files = git("ls-files", "-z", "--cached", "--others", "--exclude-standard").decode().split("\0")
    for name in filter(None, files):
        inspect(name, (ROOT / name).read_bytes(), "workspace")
    entries = git("rev-list", "--objects", "--all").splitlines()
    with subprocess.Popen(["git", "cat-file", "--batch"], cwd=ROOT, stdin=subprocess.PIPE,
                          stdout=subprocess.PIPE) as cat:
        blobs = commits = 0
        for item in entries:
            oid, _, name = item.partition(b" ")
            cat.stdin.write(oid + b"\n")
            cat.stdin.flush()
            _, kind, size = cat.stdout.readline().split()
            data = cat.stdout.read(int(size))
            require(cat.stdout.read(1) == b"\n", "git response")
            if kind == b"blob":
                inspect(name.decode(), data, "history")
                blobs += 1
            elif kind in (b"commit", b"tag"):
                # Commit messages only. Git identity is private and never exported.
                inspect("message.txt", data.partition(b"\n\n")[2], "history")
                commits += 1
        cat.stdin.close()
        require(cat.wait() == 0, "git cat-file")
    print(len(files)-1, "source files,", blobs, "unique historical blobs,", commits, "commits/tags")


def payload(path):
    with ZipFile(path) as z:
        return {n: z.read(n) for n in z.namelist()
                if n.startswith(("assets/", "lib/", "classes", "assetPackInstallTime/assets/",
                                 "base/lib/", "base/dex/", "BUNDLE-METADATA/com.android.tools.build.profiles/"))}


def compare_release_dex(old, new, bundle):
    """For this pair of builds only, account for both changed version constants."""
    key = "base/dex/classes.dex" if bundle else "classes.dex"
    prof = ("BUNDLE-METADATA/com.android.tools.build.profiles/" if bundle else "assets/dexopt/") + "baseline.prof"
    normalized = []
    for group in (old, new):
        dex = group[key]
        require(hashlib.sha1(dex[32:]).digest() == dex[12:32] and
                struct.pack("<I", zlib.adler32(dex[12:])) == dex[8:12], "DEX checksums")
        raw = group[prof]
        require(raw[:9] == b"pro\x00010\x00\x01", "Expected one DEX profile")
        body = zlib.decompress(raw[17:])
        require(body[8:12] == struct.pack("<I", zlib.crc32(dex)), "Profile CRC mismatch")
        normalized.append(body[:8] + body[12:])
    require(normalized[0] == normalized[1], "Different Android startup profile")
    a, b = old[key], new[key]
    require(len(a) == len(b), "Different DEX length")
    diff = [(i, x, y) for i, (x, y) in enumerate(zip(a[32:], b[32:]), 32) if x != y]
    require(len(diff) == 2 and diff[0][0] == a.index(b"0.6.0") + 2 and
            [(x, y) for _, x, y in diff] == [(54, 55), (6, 7)], "Unexpected release DEX delta")
    old[key], old[prof] = b, new[prof]


def compatibility():
    require(not git("diff", "--name-only", "1d96730", "--", "scripts", "scenes", "assets", "data"),
            "Game inputs changed since v0.6.0")
    for rel in FILES[3:]:
        previous = ARCHIVE / rel.replace("0.7.0", "0.6.0")
        current = BUILD / rel
        old, new = payload(previous), payload(current)
        prefix = "assetPackInstallTime/assets/" if rel.endswith(".aab") else "assets/"
        settings, index = prefix+"project.binary", prefix+"assets.sparsepck"
        require(set(old) == set(new), "APK or bundle payload inventory")
        require(old[settings].replace(b"0.6.0", b"0.7.0") == new[settings], "Godot configuration")
        # Godot sparse PCK entries use MD5 for the asset index, never for authentication.
        old[index] = old[index].replace(hashlib.md5(old[settings]).digest(), hashlib.md5(new[settings]).digest())
        old[settings] = new[settings]
        if STEM in rel:
            compare_release_dex(old, new, rel.endswith(".aab"))
        require(old == new, "Payload differs beyond version and Godot index")
        print(current.name, len(new), "v0.6.0 payload entries equivalent after version normalization")


def packages():
    records = []
    checks = json.loads((BUILD / f"android/{STEM}-checks.json").read_text(encoding="utf8"))
    require(checks["version"] == "0.7.0" and checks["code"] == 7 and not checks["permissions"], "Android checks")
    for rel in FILES:
        path = BUILD / rel
        raw = path.read_bytes()
        sha = hashlib.sha256(raw).hexdigest()
        records.append(f"{sha}  {rel}")
        if path.suffix in (".exe", ".pck"):
            inspect(path.name, raw, "delivery")
            continue
        if STEM in rel:
            require(checks[path.suffix[1:]]["sha256"] == sha, "Android verification report out of date")
        with ZipFile(path) as z:
            names = z.namelist()
            require(len(names) == len(set(names)), "Duplicate archive member")
            if path.suffix == ".zip":
                require(set(names) == LICENSES | {"KivrimKargo.exe", "KivrimKargo.pck"}, "ZIP inventory")
            else:
                require(sum("/data/levels/" in n and n.endswith(".json") for n in names) == 162, "Levels")
            for name in names:
                data = z.read(name)  # includes CRC verification
                if path.suffix == ".zip":
                    require(data == (BUILD / "windows" / name).read_bytes(), "Windows member mismatch")
                if "/data/levels/" in name:
                    require(data == (ROOT / "data/levels" / Path(name).name).read_bytes(), "Level differs")
                inspect(name, data, "delivery")
        print(path.name, len(names), "entries checked")
    return records


if __name__ == "__main__":
    sources()
    compatibility()
    records = packages()
    if hits:
        for (area, category), count in hits.items():
            print("REVIEW", area, category, count)
        raise SystemExit(1)
    (BUILD / "SHA256-0.7.0-rc1.txt").write_text("\n".join(records)+"\n", encoding="ascii")
    print("PASS limited static audit and six SHA-256 digests")
