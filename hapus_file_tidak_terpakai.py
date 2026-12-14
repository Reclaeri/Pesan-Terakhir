"""Pindahkan file tak terpakai ke folder _sampah_cadangan (bisa dikembalikan).
Jalankan dari folder project (yang berisi assets/, scripts/, scenes/, data/):
    python hapus_file_tidak_terpakai.py
Setelah game dicek aman, folder _sampah_cadangan boleh dihapus."""
import os, shutil
daftar = [l.strip() for l in open("DAFTAR_HAPUS.txt", encoding="utf8") if l.strip()]
n = 0
for p in daftar:
    if os.path.exists(p):
        dst = os.path.join("_sampah_cadangan", p)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.move(p, dst)
        n += 1
print("Dipindahkan:", n, "file ke _sampah_cadangan/")
