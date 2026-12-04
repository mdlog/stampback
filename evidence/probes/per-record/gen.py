# Each filetest performs a prefix of a fixed op sequence; per-op bytes = diff of consecutive prefixes.
# usage: python3 gen.py three-indexes BCAD   |   python3 gen.py one-index EFG
import os, sys, random
root = sys.argv[1]; variants = sys.argv[2]; ft = os.path.join(root, "r/ix/filetests")
ALPH = "acdefghjklmnpqrstuvwxyz023456789"
def addr(i): return "g1" + ALPH[i % 32] * 19 + ALPH[(i // 32) % 32] * 19
TEXT = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."
random.seed(7)
N = 48
recips = [random.randrange(12) for _ in range(N)]      # 12 addressees, uneven
order = list(range(1, N + 1)); random.shuffle(order)  # random pickup order
ops = [("P", recips[i]) for i in range(N)] + [("K", recips[n - 1], n) for n in order]
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "ops.txt"), "w").write(repr(ops))
def line(v, op):
    if op[0] == "P": return '\tix.Post%s(cross(cur), address("%s"), text)' % (v, addr(op[1]))
    return '\tix.Pick%s(cross(cur), address("%s"), %d)' % (v, addr(op[1]), op[2])
n = 0
for v in variants:
    for k in range(0, len(ops) + 1):
        body = "\n".join(line(v, o) for o in ops[:k]) or "\t_ = ix.Render"
        src = '''// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/ix"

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
// gno.land/r/spike/ix: 0
''' % (TEXT, body)
        open(os.path.join(ft, "z_%s_%03d_filetest.gno" % (v.lower(), k)), "w").write(src); n += 1
print("generated", n)
