# Mill Street art pipeline

Use Blender 5.3.1 and a clean scene. The build scripts create a new scene and save a copy under art/MillStreet.blend. For a full rebuild, run this from the Blender Python console with the absolute repository root.

```python
from pathlib import Path
root = Path(r"C:/Users/PC/Desktop/fixphone")
for name in ("workshop.py", "characters.py", "tools.py", "export.py"):
    path = root / "art" / name
    exec(compile(path.read_text(encoding="utf8"), str(path), "exec"), {"ROOT": str(root)})
```

For edits to existing Blender objects, open MillStreet.blend, select the service lab scene and run only export.py. The exporter reads each object's tone property, evaluates geometry in world space and converts Blender XYZ to Roblox XZ−Y. It skips small bevels on selected props. Hidden collections provide variants that the client places as needed. The phone's moving components are split by object name. Keep those names when editing.

Install the Python package zstandard, then run `python art/pack.py` at the repository root. This writes base64 Zstandard streams into src/Assets. Rebuild the place with Rojo as described in the main README. Use a separate output name while the original file is open in Studio.

The geometry contains color values, not the Cycles node graphs. The Blender source retains the material nodes and camera rig.
