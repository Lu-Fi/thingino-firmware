#!/usr/bin/env python3
# Build-time board json for the U-Boot and kernel DT injectors: the profile's
# thingino.json with the user layers (THINGINO_USER_JSON_FILES) merged on top,
# the same order the image's /etc/thingino.json gets them. Without this a user
# gpio override (e.g. gpio.mmc_cd = -1) reached the runtime json but not the DTs.
# Usage: board-json.py <profile thingino.json> [user.json ...] <out.json>
# A missing profile json removes <out.json>, so the injectors self-skip as before.
import json
import os
import sys


def merge(dst, src):
    for k, v in src.items():
        if isinstance(v, dict) and isinstance(dst.get(k), dict):
            merge(dst[k], v)
        else:
            dst[k] = v
    return dst


def main():
    if len(sys.argv) < 3:
        sys.exit("usage: board-json.py <profile.json> [user.json ...] <out.json>")
    prof, users, out = sys.argv[1], sys.argv[2:-1], sys.argv[-1]
    if not os.path.isfile(prof):
        if os.path.exists(out):
            os.remove(out)
        return
    with open(prof) as f:
        data = json.load(f)
    for u in users:
        if os.path.isfile(u) and os.path.getsize(u) > 0:
            with open(u) as f:
                merge(data, json.load(f))
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    with open(out, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")


if __name__ == "__main__":
    main()
