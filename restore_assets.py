#!/usr/bin/env python3
"""Restore Toy Dealer Sim assets from assets_b64/ (base64 parts) into assets/."""
import base64, hashlib, json, os, sys, zipfile
ROOT=os.path.dirname(os.path.abspath(__file__))
def main():
    with open(os.path.join(ROOT,"assets_b64","manifest.json"),encoding="utf-8") as fh:
        m=json.load(fh)
    chunks=[]
    for i in range(m["parts"]):
        with open(os.path.join(ROOT,"assets_b64",f"part{i:02d}.b64"),encoding="ascii") as fh:
            chunks.append(fh.read())
    data=base64.b64decode("".join(chunks))
    if hashlib.sha256(data).hexdigest()!=m["sha256"]:
        print("ERROR: hash mismatch"); return 1
    tmp=os.path.join(ROOT,"assets_restored.zip")
    open(tmp,"wb").write(data)
    with zipfile.ZipFile(tmp) as zf:
        names=zf.namelist(); zf.extractall(ROOT)
    os.remove(tmp)
    print(f"GOTOVO: {len(names)} files restored. Open Godot 4 -> Import -> project.godot -> Play (F5).")
    return 0
if __name__=="__main__":
    sys.exit(main())
