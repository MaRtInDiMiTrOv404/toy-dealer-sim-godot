#!/usr/bin/env python3
"""Възстановява 3D моделите и звуците на Toy Dealer Sim от assets_b64/.

GitHub качването през Muse не приема бинарни файлове, затова активите
(121 GLB модела, 68 PNG текстури, 10 OGG звука и .import файловете) са
записани като base64 текстови части. Този скрипт ги събира обратно,
проверява SHA-256 хеша и разархивира в assets/.
"""
import base64
import hashlib
import json
import os
import sys
import zipfile

ROOT = os.path.dirname(os.path.abspath(__file__))
PARTS_DIR = os.path.join(ROOT, "assets_b64")


def main() -> int:
    manifest_path = os.path.join(PARTS_DIR, "manifest.json")
    with open(manifest_path, encoding="utf-8") as fh:
        manifest = json.load(fh)

    chunks = []
    for i in range(manifest["parts"]):
        part_path = os.path.join(PARTS_DIR, f"part{i:02d}.b64")
        if not os.path.exists(part_path):
            print(f"ГРЕШКА: липсва {part_path}")
            return 1
        with open(part_path, encoding="ascii") as fh:
            chunks.append(fh.read())

    data = base64.b64decode("".join(chunks))
    digest = hashlib.sha256(data).hexdigest()
    if digest != manifest["sha256"]:
        print("ГРЕШКА: хешът не съвпада — файловете са повредени при сваляне.")
        print(f"  очакван: {manifest['sha256']}")
        print(f"  получен: {digest}")
        return 1

    archive_path = os.path.join(ROOT, "assets_restored.zip")
    with open(archive_path, "wb") as fh:
        fh.write(data)

    with zipfile.ZipFile(archive_path) as zf:
        names = zf.namelist()
        zf.extractall(ROOT)
    os.remove(archive_path)

    print(f"ГОТОВО: възстановени {len(names)} файла в assets/ "
          f"({manifest['glb']} GLB модела, {manifest['png']} PNG, "
          f"{manifest['ogg']} OGG звука). Хешът съвпада.")
    print("Сега отвори Godot 4 -> Import -> project.godot -> Play (F5).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
