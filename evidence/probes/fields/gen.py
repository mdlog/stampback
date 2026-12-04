import os, sys
root = sys.argv[1]; ft = os.path.join(root, "r/fld/filetests")
A = "g1" + "a"*38
def text(n):
    base = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."
    s = (base * 4)[:n]
    return s
n=0
for v in "ABCDEFG":
    for tl in (0, 101, 280):
        for k in (0,1,2,3):
            body = "\n".join('\tfld.Leave%s(cross(cur), address("%s"), text)' % (v, A) for _ in range(k)) or "\t_ = fld.Render"
            src = '''// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/fld"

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
// gno.land/r/spike/fld: 0
''' % (text(tl), body)
            open(os.path.join(ft, "z_%s_t%03d_%d_filetest.gno" % (v.lower(), tl, k)), "w").write(src); n+=1
print("generated", n)
