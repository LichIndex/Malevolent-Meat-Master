"""Pull single files out of a big remote zip (Godot's 1.3 GB export templates) with HTTP range
requests, so CI downloads ~110 MB instead of the whole archive. Standard library only.
    python3 fetch_from_zip.py <url> <out_dir> <name suffix> [<name suffix> ...]
"""
import sys, io, zipfile, urllib.request

class HttpRange(io.RawIOBase):
    def __init__(self, url):
        req = urllib.request.Request(url, method="HEAD")
        with urllib.request.urlopen(req, timeout=60) as r:
            self.url = r.geturl()
            self.size = int(r.headers["Content-Length"])
        self.pos = 0
    def seekable(self): return True
    def readable(self): return True
    def tell(self): return self.pos
    def seek(self, off, whence=0):
        if whence == 0: self.pos = off
        elif whence == 1: self.pos += off
        else: self.pos = self.size + off
        return self.pos
    def read(self, n=-1):
        if n is None or n < 0: n = self.size - self.pos
        if n == 0 or self.pos >= self.size: return b""
        end = min(self.size, self.pos + n) - 1
        req = urllib.request.Request(self.url, headers={"Range": "bytes=%d-%d" % (self.pos, end)})
        with urllib.request.urlopen(req, timeout=600) as r:
            data = r.read()
        self.pos += len(data)
        return data
    def readinto(self, b):
        d = self.read(len(b)); b[:len(d)] = d; return len(d)

url, out_dir = sys.argv[1], sys.argv[2]
want = sys.argv[3:]
f = HttpRange(url)
print("archive size", f.size)
z = zipfile.ZipFile(io.BufferedReader(f, buffer_size=1 << 20))
for i in z.infolist():
    if any(w in i.filename for w in want) or not want:
        print(i.filename, i.file_size)
for w in want:
    for i in z.infolist():
        if i.filename.endswith(w):
            data = z.read(i)
            open(out_dir + "/" + i.filename.split("/")[-1], "wb").write(data)
            print("saved", i.filename, len(data))
