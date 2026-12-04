import os, re, sys, glob
ft = os.path.join(sys.argv[1], "r/box/filetests")
res = {}
for f in sorted(glob.glob(os.path.join(ft, "z_v*_filetest.gno"))):
    m = re.match(r"z_v(\d)_(\w+?)_(\d+)_filetest\.gno", os.path.basename(f))
    v, s, k = int(m.group(1)), m.group(2), int(m.group(3))
    t = open(f).read()
    st = re.search(r"// Storage:\n((?:// .*\n?)+)", t)
    b = 0
    if st:
        mm = re.search(r"gno\.land/r/spike/box: (-?\d+)", st.group(1))
        if mm: b = int(mm.group(1))
    g = re.search(r"// Gas:\n// (\d+)", t)
    err = re.search(r"// Error:\n// (.*)", t)
    res[(v, s, k)] = (b, int(g.group(1)) if g else None, err.group(1) if err else None)
names = {1:"V1 *inbox, rebuild", 2:"V2 *inbox, shift+zero", 3:"V3 *inbox, naive shift", 4:"V4 []note value", 5:"V5 node/note value", 6:"V6 node/note ptr", 7:"V7 map[addr][]note"}
for s, label in (("one","one inbox: L L L, pickup #2, #1, #3"), ("many","8 inboxes: 8 x L (new recipient each), then 8 x pickup"), ("fill","one inbox: 16 x L then 16 x pickup (sampled)")):
    print("=== %s ===" % label)
    ks = sorted({k for (v, ss, k) in res if ss == s})
    print("%-24s" % "cumulative bytes @step" + "".join("%8d" % k for k in ks))
    for v in range(1, 8):
        row = [res.get((v, s, k)) for k in ks]
        print("%-24s" % names[v] + "".join(("%8s" % ("ERR" if r[2] else r[0])) if r else "%8s" % "-" for r in row))
    print("%-24s" % "gas @step (V1)" + "".join("%8s" % (str(round(res[(1, s, k)][1]/1e6, 2)) + "M") for k in ks))
    print("%-24s" % "gas @step (V5)" + "".join("%8s" % (str(round(res[(5, s, k)][1]/1e6, 2)) + "M") for k in ks))
    print()
errs = {(v,s,k): r[2] for (v,s,k), r in res.items() if r[2]}
print("errors:", errs if errs else "none")
