#!/usr/bin/env python3
"""Read the storage and gas goldens and print the tables the README quotes.

Every number printed here comes from a `// Storage:` or `// Gas:` line that
`gno test` checks, so `gno test ./...` passing means these tables still hold.
"""
import ast
import os
import re
import statistics as st

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SB = "gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1"
PRICE = 100  # ugnot per byte


def golden(path):
    src = open(path).read()
    storage = re.search(re.escape(SB) + r": (-?\d+)", src.split("// Storage:")[1])
    gas = re.search(r"// Gas:\n// (\d+)", src)
    # a realm whose storage did not change is not listed
    return int(storage.group(1)) if storage else 0, int(gas.group(1))


def gnot(b):
    return "%.4f" % (b * PRICE / 1e6)


def scale():
    ft = os.path.join(ROOT, "realm", "filetests")
    print("## Scale (realm/filetests/z_scale_*)\n")
    print("| postcards already stored | bytes per stored postcard | next post: charge | its pickup: refund | refund − charge | pickup of the oldest postcard: refund | after draining all | gas: post / pickup |")
    print("|---:|---:|---:|---:|---:|---:|---:|---:|")
    for n in (1, 16, 256, 1024):
        g = {s: golden(os.path.join(ft, "z_scale_%04d_%s_filetest.gno" % (n, s)))
             for s in ("a_setup", "b_post", "c_pickup_new", "d_pickup_old", "e_drain")}
        a, b, c, d, e = (g[s][0] for s in ("a_setup", "b_post", "c_pickup_new", "d_pickup_old", "e_drain"))
        charge, refund, refund_old = b - a, b - c, b - d
        gas_post = g["b_post"][1] - g["a_setup"][1]
        gas_pick = g["c_pickup_new"][1] - g["b_post"][1]
        print("| %d | %d | %d B (%s GNOT) | %d B | %+d B | %d B | %d B | %d / %d |" % (
            n, a // n, charge, gnot(charge), refund, refund - charge, refund_old, e, gas_post, gas_pick))
    print()


def sequence():
    out = os.path.join(ROOT, "evidence", "refund-error")
    ops = ast.literal_eval(open(os.path.join(out, "ops.txt")).read())
    vals = [golden(os.path.join(out, "filetests", "z_seq_%03d_filetest.gno" % k)) for k in range(len(ops) + 1)]
    n = sum(1 for o in ops if o[0] == "post")
    delta = [vals[k + 1][0] - vals[k][0] for k in range(len(ops))]
    gas = [vals[k + 1][1] - vals[k][1] for k in range(len(ops))]
    charge = {i + 1: delta[i] for i in range(n)}
    refund = {ops[n + j][2]: -delta[n + j] for j in range(n)}
    err = sorted(refund[i] - charge[i] for i in range(1, n + 1))
    print("## One postcard's pickup against its own post (evidence/refund-error)\n")
    print("%d postcards to 12 addressees, then picked up in a random order (ops.txt).\n" % n)
    print("| | min | median | max |")
    print("|---|---:|---:|---:|")
    print("| charge of a post (bytes) | %d | %d | %d |" % (min(delta[:n]), st.median(delta[:n]), max(delta[:n])))
    print("| refund of a pickup (bytes) | %d | %d | %d |" % (min(-x for x in delta[n:]), st.median([-x for x in delta[n:]]), max(-x for x in delta[n:])))
    print("| refund − that postcard's own charge (bytes) | %d | %d | %d |" % (err[0], st.median(err), err[-1]))
    print("| gas of a post | %d | %d | %d |" % (min(gas[:n]), st.median(gas[:n]), max(gas[:n])))
    print("| gas of a pickup | %d | %d | %d |" % (min(gas[n:]), st.median(gas[n:]), max(gas[n:])))
    within = lambda b: sum(1 for x in err if abs(x) <= b)
    print("\nWithin ±16 B: %d of %d. Within ±64 B: %d of %d. Largest |error|: %d B (%s GNOT)." % (
        within(16), n, within(64), n, max(abs(x) for x in err), gnot(max(abs(x) for x in err))))
    print("Total charged %d B, total refunded %d B, left after the last pickup %d B.\n" % (
        sum(delta[:n]), -sum(delta[n:]), vals[-1][0]))


if __name__ == "__main__":
    scale()
    sequence()
