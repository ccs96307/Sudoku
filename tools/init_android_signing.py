"""Create Still Sudoku's private local Android signing setup once, never in Git.

Usage: uv run --no-project tools/init_android_signing.py
Requires JDK keytool on PATH. Back up both files privately and independently.
"""

import os
import secrets
import subprocess
from pathlib import Path


def main():
    """Create the private upload key once and refuse future overwrites."""
    destination = Path.home() / ".android" / "still-sudoku"
    store = destination / "upload.p12"
    config = destination / "key.properties"
    if destination.is_symlink() or config.exists() or store.exists():
        raise SystemExit(
            "Existing signing directory or key: never overwrite it."
        )
    os.umask(0o077)
    destination.mkdir(mode=0o700, parents=True, exist_ok=True)
    destination.chmod(0o700)
    password = secrets.token_urlsafe(42)
    alias = "still-sudoku"
    subprocess.run(
        [
            "keytool",
            "-genkeypair",
            "-keystore",
            str(store),
            "-alias",
            alias,
            "-keyalg",
            "RSA",
            "-keysize",
            "3072",
            "-sigalg",
            "SHA256withRSA",
            "-storetype",
            "PKCS12",
            "-storepass:env",
            "STILL_LOCAL_PASSWORD",
            "-keypass:env",
            "STILL_LOCAL_PASSWORD",
            "-validity",
            "12000",
            "-dname",
            "CN=Still Sudoku",
            "-noprompt",
        ],
        check=True,
        env={**os.environ, "STILL_LOCAL_PASSWORD": password},
    )
    store.chmod(0o600)
    with config.open("x") as settings:
        settings.write(f"storeFile={store.as_posix()}\nkeyAlias={alias}\n")
        settings.write(f"storePassword={password}\nkeyPassword={password}\n")
    config.chmod(0o600)
    print(f"Securely back up {destination} outside the repository.")


if __name__ == "__main__":
    main()
