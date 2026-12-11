import hashlib
import json
import os
import re
import sys
import tempfile
from pathlib import Path


def read_json(path):
    try:
        value = json.loads(path.read_text())
    except FileNotFoundError:
        return {}
    if not isinstance(value, dict):
        raise ValueError(f"Expected a JSON object: {path}")
    return value


def digest(data):
    return hashlib.sha256(data).hexdigest()


def atomic_write(path, data):
    if path.is_file() and not path.is_symlink() and path.read_bytes() == data:
        return
    fd, temporary = tempfile.mkstemp(prefix=".nix-sunbird-", dir=path.parent)
    try:
        with os.fdopen(fd, "wb") as file:
            file.write(data)
            file.flush()
            os.fsync(file.fileno())
        os.replace(temporary, path)
    finally:
        Path(temporary).unlink(missing_ok=True)


def write_json(path, value):
    atomic_write(path, (json.dumps(value, indent=2, sort_keys=True) + "\n").encode())


def sync(policy, bundles, home):
    wanted = policy["plugins"]
    requested = set(policy["enabled"])
    if not requested <= wanted.keys():
        raise ValueError("Enabled plugins must be installed")
    settings = policy["settings"]
    plugins = home / "plugins"
    state_path = home / "nix-managed-plugins.json"
    choices_path = home / "plugins.json"
    old = {
        name: {"hash": value, "format": "wasm"} if isinstance(value, str) else value
        for name, value in read_json(state_path).items()
    }
    choices = read_json(choices_path)
    for name in set(wanted) | set(old):
        if not re.fullmatch(r"[A-Za-z0-9_-]+", name):
            raise ValueError(f"Invalid plugin name: {name}")
    data = {}
    for name, spec in wanted.items():
        ext = spec["format"]
        if ext not in ("js", "wasm"):
            raise ValueError(f"Invalid plugin format: {name}")
        blob = (bundles / f"{name}.{ext}").read_bytes()
        if digest(blob) != spec["hash"] or (ext == "wasm" and not blob.startswith(b"\x00asm")):
            raise ValueError(f"Invalid bundle: {name}")
        if ext == "js":
            blob.decode("utf-8")
        data[name] = blob

    enabled = set(choices.get("enabled", []))
    disabled = set(choices.get("disabled", []))
    current_settings = choices.get("settings", {})
    if not isinstance(current_settings, dict):
        raise ValueError("Invalid Sunbird settings")
    for name, options in settings.items():
        if name not in wanted or not isinstance(options, dict):
            raise ValueError(f"Invalid settings for {name}")
        current_settings.setdefault(name, {}).update(options)

    plugins.mkdir(parents=True, exist_ok=True)
    backup = home / "nix-plugin-backups"

    def save_original(path):
        original = path.read_bytes()
        backup.mkdir(exist_ok=True)
        atomic_write(backup / f"{digest(original)}-{path.name}", original)

    for name, blob in data.items():
        ext = wanted[name]["format"]
        path = plugins / f"{name}.{ext}"
        if path.exists() and digest(path.read_bytes()) != digest(blob):
            if digest(path.read_bytes()) != old.get(name, {}).get("hash"):
                save_original(path)
        atomic_write(path, blob)
        other_ext = "js" if ext == "wasm" else "wasm"
        legacy = plugins / f"{name}.{other_ext}"
        if legacy.exists():
            save_original(legacy)
            legacy.unlink()

    for name in old.keys() - wanted.keys():
        ext = old[name]["format"]
        if ext not in ("js", "wasm"):
            raise ValueError(f"Invalid previous format: {name}")
        path = plugins / f"{name}.{ext}"
        if path.exists():
            if digest(path.read_bytes()) != old[name]["hash"]:
                save_original(path)
            path.unlink()

    enabled.difference_update(old.keys() - wanted.keys())
    disabled.difference_update(old.keys() - wanted.keys())
    enabled.difference_update(wanted)
    disabled.difference_update(wanted)
    enabled.update(requested)
    disabled.update(wanted.keys() - requested)
    choices.update(enabled=sorted(enabled), disabled=sorted(disabled), settings=current_settings)
    write_json(choices_path, choices)
    write_json(state_path, wanted)


if __name__ == "__main__":
    policy, bundles, home = map(Path, sys.argv[1:])
    sync(read_json(policy), bundles, home)
