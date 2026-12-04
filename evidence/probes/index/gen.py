import os, sys
root = sys.argv[1]; ft = os.path.join(root, "r/bp/filetests")
ALPH = "abcdefghjkmnpqrstuvwxyz023456789"
def addr(i):
    return "g1" + ALPH[i % 32] * 19 + ALPH[(i // 32) % 32] * 19
TEXT = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."
def leave(v, i): return '\tbp.Leave%s(cross(cur), address("%s"), text)' % (v, addr(i))
def pick(v, i, nid): return '\tbp.Pickup%s(cross(cur), address("%s"), %d)' % (v, addr(i), nid)
n = 0
def emit(name, body):
    global n
    src = '''// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/bp"

const text = "%s"

func main(cur realm) {
%s
	println("ok")
}

// Output:
// ok

// Gas:
// 0

// Storage:
// gno.land/r/spike/bp: 0
''' % (TEXT, body or "\t_ = bp.Render")
    open(os.path.join(ft, name), "w").write(src); n += 1
for v in "HJKLM":
    # many: R recipients, one note each
    for R in (0, 1, 2, 8, 31, 32, 33, 64, 128, 256):
        emit("z_%s_many_%03d_filetest.gno" % (v.lower(), R), "\n".join(leave(v, i) for i in range(R)))
    # fill one inbox with k notes
    for k in (1, 2, 8, 16):
        emit("z_%s_fill_%03d_filetest.gno" % (v.lower(), k), "\n".join(leave(v, 0) for _ in range(k)))
    # round trip: 64 recipients then all picked up; and 16 in one inbox then all picked up
    emit("z_%s_rtmany_filetest.gno" % v.lower(), "\n".join([leave(v, i) for i in range(64)] + [pick(v, i, i + 1) for i in range(64)]))
    emit("z_%s_rtfill_filetest.gno" % v.lower(), "\n".join([leave(v, 0) for _ in range(16)] + [pick(v, 0, i + 1) for i in range(16)]))
print("generated", n)
