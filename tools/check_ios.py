"""Check the offline iOS source or an exported, internally signed IPA.

Run: uv run --no-project tools/check_ios.py [--build NUMBER app.ipa]
"""

import argparse
import json
import plistlib
import re
import struct
import zipfile
from pathlib import Path

APP = Path(__file__).resolve().parents[1] / "flutter_app"
IOS = APP / "ios"
RUNNER = IOS / "Runner"
BUNDLE = "io.github.ccs96307.stillsudoku"
PERMISSIONS = ("NSCameraUsageDescription", "NSPhotoLibraryUsageDescription")


def require(value, message):
    """Exit with a meaningful error even under python -O."""
    if not value:
        raise SystemExit(message)


def check_info(info):
    """Enforce portrait, on-device photo access and export declarations."""
    require(info["CFBundleDisplayName"] == "Still Sudoku", "Wrong display name")
    for suffix in ("", "~ipad"):
        key = "UISupportedInterfaceOrientations" + suffix
        require(info[key] == ["UIInterfaceOrientationPortrait"], key)
    require(info["UIRequiresFullScreen"] is True, "Unexpected multitasking")
    require(info["ITSAppUsesNonExemptEncryption"] is False, "Check encryption")
    for key in PERMISSIONS:
        require(info.get(key, "").strip(), f"Missing {key}")
    for key in (
        "NSMicrophoneUsageDescription",
        "NSPhotoLibraryAddUsageDescription",
    ):
        require(key not in info, f"Unexpected permission: {key}")
    scenes = info["UIApplicationSceneManifest"]["UISceneConfigurations"]
    scene = scenes["UIWindowSceneSessionRoleApplication"][0]
    require(
        scene["UISceneDelegateClassName"] == "FlutterSceneDelegate",
        "Missing Flutter scene delegate",
    )


def check_source():
    """Check the Xcode project, privacy manifest and RGB assets on any OS."""
    check_info(plistlib.loads((RUNNER / "Info.plist").read_bytes()))
    privacy = plistlib.loads((RUNNER / "PrivacyInfo.xcprivacy").read_bytes())
    require(privacy["NSPrivacyTracking"] is False, "Unexpected tracking")
    require(not privacy["NSPrivacyCollectedDataTypes"], "Check data collection")
    project = (IOS / "Runner.xcodeproj/project.pbxproj").read_text()
    require(
        project.count(f"PRODUCT_BUNDLE_IDENTIFIER = {BUNDLE};") == 3,
        "Inconsistent bundle identifier",
    )
    for item in ("InfoPlist.strings", "PrivacyInfo.xcprivacy"):
        require(f"{item} in Resources" in project, f"Missing resource: {item}")
    for lang in ("en", "zh-Hant"):
        path = RUNNER / f"{lang}.lproj/InfoPlist.strings"
        for key in PERMISSIONS:
            require(f'"{key}"' in path.read_text(), f"{lang}: missing {key}")
    for catalog in ("AppIcon.appiconset", "LaunchImage.imageset"):
        directory = RUNNER / "Assets.xcassets" / catalog
        entries = json.loads((directory / "Contents.json").read_text())[
            "images"
        ]
        require(entries, f"Empty catalog: {catalog}")
        for entry in entries:
            path = directory / entry["filename"]
            scale = int(entry["scale"].rstrip("x"))
            size = int(float(entry.get("size", "112").split("x")[0]) * scale)
            data = path.read_bytes()
            require(data[:8] == b"\x89PNG\r\n\x1a\n", f"Bad PNG: {path}")
            require(
                struct.unpack(">IIBB", data[16:26]) == (size, size, 8, 2),
                f"Expected {size}px opaque RGB: {path}",
            )
    print("iOS source OK: bundle, orientation, privacy, prompts, RGB icons.")


def check_ipa(path, build):
    """Inspect the exported archive without copying any signing credentials."""
    with zipfile.ZipFile(path) as ipa:
        names = ipa.namelist()
        roots = [
            n
            for n in names
            if re.fullmatch(r"Payload/[^/]+\.app/Info.plist", n)
        ]
        require(len(roots) == 1, "Expected a single iOS app")
        root = roots[0].removesuffix("Info.plist")
        info = plistlib.loads(ipa.read(roots[0]))
        check_info(info)
        require(info["CFBundleIdentifier"] == BUNDLE, "Wrong signed bundle")
        version = info["CFBundleShortVersionString"]
        number = info["CFBundleVersion"]
        if build:
            require(number == build, f"Unexpected build number: {number}")
        for resource in (
            "embedded.mobileprovision",
            "_CodeSignature/CodeResources",
            "PrivacyInfo.xcprivacy",
            "en.lproj/InfoPlist.strings",
            "zh-Hant.lproj/InfoPlist.strings",
            "Assets.car",
        ):
            require(root + resource in names, f"Missing from IPA: {resource}")
        weights = "Frameworks/App.framework/flutter_assets/assets/digits.bin"
        require(
            ipa.read(root + weights)
            == (APP / "assets/digits.bin").read_bytes(),
            "Offline recognition model differs from source",
        )
        print(f"IPA OK: {BUNDLE} {version} ({number}), offline model verified.")


def main():
    """Check sources and optionally the release artifact."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ipa", nargs="?", type=Path)
    parser.add_argument("--build")
    args = parser.parse_args()
    check_source()
    if args.ipa:
        check_ipa(args.ipa, args.build)


if __name__ == "__main__":
    main()
