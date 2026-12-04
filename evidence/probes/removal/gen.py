import os, sys
root = sys.argv[1]
ft = os.path.join(root, "r/box/filetests")
ADDRS = ["g1%s" % (c * 38) for c in "abcdefghjkmnpqrs"]   # 40-char stand-ins (length is what matters)
TEXT = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."
# sequences: list of ops; op = ("L", recipient_index) or ("P", recipient_index, note_ordinal_1_based_global)
SEQS = {
  "one": [("L",0),("L",0),("L",0),("P",0,2),("P",0,1),("P",0,3)],
  "many": [("L",i) for i in range(8)] + [("P",i,i+1) for i in range(8)],
  "fill": [("L",0)]*16 + [("P",0,i+1) for i in range(16)],
}
def body(v, ops):
    lines=[]
    for op in ops:
        if op[0]=="L":
            lines.append('\tbox.Leave%d(cross(cur), address("%s"), text)' % (v, ADDRS[op[1]]))
        else:
            lines.append('\tbox.Pickup%d(cross(cur), address("%s"), %d)' % (v, ADDRS[op[1]], op[2]))
    return "\n".join(lines)
n=0
for v in range(1,8):
    for sname, ops in SEQS.items():
        for k in range(0, len(ops)+1):
            if sname=="fill" and k not in (0,1,2,4,8,16,17,24,31,32): continue
            name = "z_v%d_%s_%02d_filetest.gno" % (v, sname, k)
            src = '''// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/box"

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
// gno.land/r/spike/box: 0
''' % (TEXT, body(v, ops[:k]) if k else "\t_ = box.Render")
            open(os.path.join(ft, name), "w").write(src); n+=1
print("generated", n)
