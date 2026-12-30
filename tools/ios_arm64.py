"""Build the missing arm64 simulator slice. Never convert a device binary or edit a user template."""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

from ios_simulator import CheckError, check, run
from ios_toolchain import toolchain


def compile_engine(source):
    sdk = run("Simulator SDK", "xcrun", "--sdk", "iphonesimulator", "--show-sdk-path")
    toolchain_dir = Path(os.environ["DEVELOPER_DIR"]) / "Toolchains/XcodeDefault.xctoolchain"
    # Keep text shaping, the 2D physics server, compressed texture loaders, audio and save hashing.
    modules = ("camera freetype gdscript godot_physics_2d jpg mbedtls msdfgen regex svg "
               "text_server_adv text_server_fb webp basis_universal ogg vorbis")
    command = [
        sys.executable, "-m", "SCons", "-j3", "platform=ios", "target=template_debug",
        "arch=arm64", "simulator=yes", "generate_bundle=no", "vulkan=no", "metal=no",
        "opengl3=yes", "optimize=none", "debug_symbols=no", "lto=none", "disable_3d=yes",
        "scu_build=yes", "scu_limit=8", "modules_enabled_by_default=no",
        f"APPLE_TOOLCHAIN_PATH={toolchain_dir}", f"APPLE_SDK_PATH={sdk}",
        *[f"module_{module}_enabled=yes" for module in modules.split()],
    ]
    check((source / "SConstruct").is_file(), "Missing Godot source")
    # No Apple secrets, checkout contents or user paths in the compiler's public output.
    print("Compiling Godot 4.7.2 template_debug for the arm64 iOS simulator", flush=True)
    count = 0
    with subprocess.Popen(command, cwd=source, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          text=True, errors="replace") as process:
        for line in process.stdout:
            count += 1
            if count % 200 == 0:
                print("Build progress", count, flush=True)
            if re.search(r"error:|Error |Exception|scons: \*\*\*|failed|Error$|Traceback", line, re.I):
                line = re.sub(r"\S*/", "", line)
                print("SCons", line.strip()[:300], flush=True)
        check(process.wait() == 0, "Godot simulator compilation failed")


def combine(source, template, result):
    """Only the debug simulator libraries change in this fresh, per-job archive."""
    replacement = {}
    with tempfile.TemporaryDirectory() as tmp, zipfile.ZipFile(template) as original:
        for library in ("libgodot", "libgodot_camera"):
            key = f"{library}.ios.debug.xcframework/ios-arm64_x86_64-simulator/{library}.a"
            inputs = list((source / "bin").glob(f"{library}.ios.template_debug*.a"))
            check(len(inputs) == 1 and "simulator" in inputs[0].name, f"Missing {library} simulator build")
            arm = inputs[0]
            check(run("ARM64 engine", "xcrun", "lipo", "-archs", arm) == "arm64",
                  "Expected a real ARM64 simulator library")
            x86 = Path(tmp) / (library + "-original.a")
            x86.write_bytes(original.read(key))
            old = run("Original engine", "xcrun", "lipo", "-archs", x86)
            print(library, "original simulator architectures", old, flush=True)
            check(old == "x86_64", "Review changed upstream simulator template")
            merged = Path(tmp) / (library + ".a")
            run("Combine simulator architectures", "xcrun", "lipo", "-create", x86, arm, "-output", merged)
            check(set(run("Combined engine", "xcrun", "lipo", "-archs", merged).split()) == {"arm64", "x86_64"},
                  "Incomplete simulator library")
            replacement[key] = merged
        result.parent.mkdir(exist_ok=True, parents=True)
        with zipfile.ZipFile(result, "x") as output:
            for item in original.infolist():
                if item.filename in replacement:
                    output.write(replacement[item.filename], item.filename)
                else:
                    with original.open(item) as src, output.open(item.filename, "w") as dest:
                        shutil.copyfileobj(src, dest, 1024 * 1024)
    print("PASS arm64 + x86_64 simulator libraries")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("source", "template", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    try:
        check(not args.output.exists(), "Refusing to replace existing template")
        toolchain()
        compile_engine(args.source.resolve())
        combine(args.source, args.template, args.output)
    except CheckError as error:
        raise SystemExit(str(error)) from None
