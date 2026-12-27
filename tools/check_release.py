"""Cross-check a signed APK, matching AAB and the portable OCR weights.

Run: uv run --no-project tools/check_release.py path/to/app.apk path/to/app.aab
Requires GNU readelf and the Android SDK build tools (see docs/HANDOFF.md
for signature and zipalign checks that complement these file-level checks).
"""

import argparse
import hashlib
import subprocess
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ABIS = {"arm64-v8a", "armeabi-v7a", "x86_64"}
WEIGHTS = "assets/flutter_assets/assets/digits.bin"


def check(condition, message):
    """Stop on failure even if Python assertions are disabled."""
    if not condition:
        raise SystemExit(message)


def inspect(apk, bundle, cache):
    """Compare native binaries and verify all loadable ELF segments."""
    model = (ROOT / "flutter_app/assets/digits.bin").read_bytes()
    check(
        model
        == (ROOT / "web/digits.bin").read_bytes()
        == apk.read(WEIGHTS)
        == bundle.read("base/" + WEIGHTS),
        "Inconsistent OCR model",
    )
    print(
        "OCR SHA-256 across Flutter, Web, APK and AAB:",
        hashlib.sha256(model).hexdigest(),
    )
    libraries = {name for name in apk.namelist() if name.endswith(".so")}
    packaged = {
        name.removeprefix("base/")
        for name in bundle.namelist()
        if name.endswith(".so")
    }
    check(libraries == packaged, "Native library list differs from bundle")
    check({name.split("/")[1] for name in libraries} == ABIS, "Unexpected ABIs")
    for abi in ABIS:
        for name in ("libapp.so", "libflutter.so"):
            check(f"lib/{abi}/{name}" in libraries, f"Missing {abi}/{name}")
    path = cache / "test.so"
    for library in sorted(libraries):
        elf = apk.read(library)
        check(elf == bundle.read("base/" + library), f"Mismatched {library}")
        path.write_bytes(elf)
        report = subprocess.check_output(["readelf", "-lW", path], text=True)
        alignments = [
            int(line.split()[-1], 16)
            for line in report.splitlines()
            if line.strip().startswith("LOAD ")
        ]
        check(
            alignments and min(alignments) >= 16384,
            f"Insufficient page alignment: {library} {alignments}",
        )
        print(library, "LOAD alignments", alignments, "APK == AAB")
    for release in [apk, bundle]:
        check(release.testzip() is None, "Damaged ZIP")
        reject = (
            "key.properties",
            ".jks",
            ".p12",
            ".keystore",
            ".pem",
            ".dart",
            ".ndjson",
            "google-services.json",
            "libsqlite3.so",
        )
        check(
            not any(name.endswith(reject) for name in release.namelist()),
            "Unexpected development or private file in package",
        )
    print(f"PASS {len(libraries)} libs, {len(ABIS)} ABIs, 16 KiB ELF alignment")


def main():
    """Inspect the supplied pair of public Android packages."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("aab", type=Path)
    args = parser.parse_args()
    with (
        zipfile.ZipFile(args.apk) as apk,
        zipfile.ZipFile(args.aab) as bundle,
        tempfile.TemporaryDirectory() as folder,
    ):
        inspect(apk, bundle, Path(folder))


if __name__ == "__main__":
    main()
