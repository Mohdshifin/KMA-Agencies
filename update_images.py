"""Optional helper. Run:  python update_images.py
Looks in the images/ folder for files named <product id>.jpg/.jpeg/.png/.webp
and fills the "image" field in products.json for every match."""
import json, os
exts = (".jpg", ".jpeg", ".png", ".webp")
files = {f.lower(): f for f in os.listdir("images")}
data = json.load(open("products.json", encoding="utf-8"))
n = 0
for p in data:
    for e in exts:
        if p["id"] + e in files:
            p["image"] = files[p["id"] + e]; n += 1; break
json.dump(data, open("products.json", "w", encoding="utf-8"), indent=2, ensure_ascii=False)
print(f"Linked {n} product images.")
