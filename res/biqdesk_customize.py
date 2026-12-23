#!/usr/bin/env python3
"""Apply TrackDesk build-time defaults without changing the upstream submodule."""

import argparse
from pathlib import Path


def replace_exact(path: Path, old: str, new: str, expected: int = 1) -> None:
    text = path.read_text(encoding="utf-8")
    actual = text.count(old)
    if actual != expected:
        raise RuntimeError(
            f"{path}: expected {expected} occurrence(s) of {old!r}, found {actual}"
        )
    path.write_text(text.replace(old, new), encoding="utf-8")


def customize_common(root: Path) -> None:
    config = root / "libs/hbb_common/src/config.rs"
    replace_exact(
        config,
        'keys::OPTION_VIEW_STYLE => self.get_string(key, "original", vec!["adaptive"])',
        'keys::OPTION_VIEW_STYLE => self.get_string(key, "adaptive", vec!["original"])',
    )
    replace_exact(
        config,
        'RwLock::new("RustDesk".to_owned())',
        'RwLock::new("TrackDesk".to_owned())',
    )
    replace_exact(
        config,
        '["rs-ny.rustdesk.com"]',
        '["129.101.99.7"]',
    )
    replace_exact(
        config,
        "OeVuKk5nlHiXp+APNn0Y3pC1Iwpwn44JGqrQCsWqmBw=",
        "iP2pdKgcs31Amxu8HQSFwnhXnvZ49cvUvx3klIQVIVw=",
    )
    replace_exact(
        config,
        "pub static ref DEFAULT_SETTINGS: RwLock<HashMap<String, String>> = Default::default();",
        """pub static ref DEFAULT_SETTINGS: RwLock<HashMap<String, String>> = RwLock::new(HashMap::from([
        ("approve-mode".to_owned(), "click".to_owned()),
    ]));""",
    )


def customize_macos(root: Path) -> None:
    bundle_id = "ru.b-iq.trackdesk"
    replace_exact(
        root / "flutter/macos/Runner.xcodeproj/project.pbxproj",
        "PRODUCT_BUNDLE_IDENTIFIER = com.carriez.rustdesk;",
        f"PRODUCT_BUNDLE_IDENTIFIER = {bundle_id};",
        expected=3,
    )
    replace_exact(
        root / "flutter/macos/Runner/Configs/AppInfo.xcconfig",
        "PRODUCT_BUNDLE_IDENTIFIER = com.carriez.flutterHbb",
        f"PRODUCT_BUNDLE_IDENTIFIER = {bundle_id}",
    )
    replace_exact(
        root / "flutter/macos/Runner/Info.plist",
        "<string>com.carriez.trackdesk</string>",
        f"<string>{bundle_id}</string>",
    )
    replace_exact(
        root / "flutter/macos/Runner/Configs/AppInfo.xcconfig",
        "PRODUCT_NAME = RustDesk",
        "PRODUCT_NAME = TrackDesk",
    )
    replace_exact(
        root / "flutter/macos/Runner.xcodeproj/project.pbxproj",
        "RustDesk.app",
        "TrackDesk.app",
        expected=4,
    )
    replace_exact(
        root
        / "flutter/macos/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme",
        "RustDesk.app",
        "TrackDesk.app",
        expected=4,
    )
    replace_exact(
        root / "flutter/macos/Runner/Base.lproj/MainMenu.xib",
        'customModule="RustDesk"',
        'customModule="TrackDesk"',
        expected=2,
    )
    replace_exact(
        root / "build.py",
        "Release/RustDesk.app/Contents/MacOS/",
        "Release/TrackDesk.app/Contents/MacOS/",
    )


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, default=Path.cwd())
    parser.add_argument("--macos", action="store_true")
    args = parser.parse_args()
    root = args.root.resolve()
    customize_common(root)
    for name in ("icon.png", "icon.ico"):
        (root / "flutter/assets" / name).write_bytes((root / "res" / name).read_bytes())
    if args.macos:
        (root / "flutter/assets/tray-template.png").write_bytes((root / "res/mac-tray-dark-x2.png").read_bytes())
        customize_macos(root)
    print("TrackDesk defaults applied; click confirmation is the initial approve mode.")


if __name__ == "__main__":
    main()
