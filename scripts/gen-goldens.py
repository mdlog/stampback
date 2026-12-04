#!/usr/bin/env python3
"""Write the generated golden filetests.

  realm/filetests/z_scale_*        storage and gas at N = 1, 16, 256, 1024 postcards
  evidence/refund-error/filetests  one filetest per prefix of a random post/pickup
                                   sequence, to measure each pickup against its own post

Goldens start as placeholders; fill them with
  gno test --update-golden-tests -run '^\\./.*_filetest' <dir>   (twice: the second pass reaches a fixpoint)
then read them with scripts/tabulate.py.
"""
import os
import random
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SB = "gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1"
TEXT = "x" * 100  # a 100-byte postcard

HEADER = """// PKGPATH: gno.land/r/test/{pkg}
package {pkg}

import (
	"strconv"
	"testing"

	"gno.land/p/nt/testutils/v0"
	stampback "{sb}"
)

var text = "{text}"

func rcpt(i int) address   {{ return testutils.TestAddress("rcpt-" + strconv.Itoa(i)) }}
func sender(i int) address {{ return testutils.TestAddress("sender-" + strconv.Itoa(i)) }}

func post(cur realm, from, to address) uint64 {{
	testing.SetRealm(testing.NewUserRealm(from))
	return stampback.Post(cross(cur), to, text, 1)
}}

func pickUp(cur realm, to address, id uint64) {{
	testing.SetRealm(testing.NewUserRealm(to))
	stampback.PickUp(cross(cur), id)
}}
"""

FOOTER = """
// Output:
// ok

// Gas:
// 0

// Storage:
// {sb}: 0
"""


def write(path, pkg, body):
    src = HEADER.format(pkg=pkg, sb=SB, text=TEXT) + "\nfunc main(cur realm) {\n" + body + '\tprintln("ok")\n}\n' + FOOTER.format(sb=SB)
    with open(path, "w") as f:
        f.write(src)


def scale(n):
    """Steps for one size. Postcard i goes to rcpt(i % 32) from sender((i / 32) % 32),
    so no inbox holds more than 32 and no sender has more than one per inbox."""
    setup = "\tfor i := 0; i < %d; i++ {\n\t\tpost(cur, sender((i/32)%%32), rcpt(i%%32))\n\t}\n" % n
    x = "\tx := post(cur, testutils.TestAddress(\"newcomer\"), rcpt(0))\n\t_ = x\n"
    return {
        "a_setup": setup,
        "b_post": setup + x,
        "c_pickup_new": setup + x + "\tpickUp(cur, rcpt(0), x)\n",
        # the oldest postcard in rcpt(0)'s inbox has id 1
        "d_pickup_old": setup + x + "\tpickUp(cur, rcpt(0), 1)\n",
        # drain everything through all three ways out
        "e_drain": setup + x + """	pickUp(cur, rcpt(0), x)
	testing.SkipHeights(720) // the postcards expire
	for i := 0; i < %d; i++ {
		id := uint64(i + 1)
		switch i %% 4 {
		case 0, 1:
			pickUp(cur, rcpt(i%%32), id)
		case 2:
			testing.SetRealm(testing.NewUserRealm(sender((i / 32) %% 32)))
			stampback.Reclaim(cross(cur), rcpt(i%%32), id)
		case 3:
			if i < 4 {
				testing.SkipHeights(24 * 720) // grace ends: anyone may sweep
			}
			testing.SetRealm(testing.NewUserRealm(testutils.TestAddress("sweeper")))
			stampback.Sweep(cross(cur), rcpt(i%%32), id)
		}
	}
	if stampback.Waiting(rcpt(0)) != 0 {
		panic("not drained")
	}
""" % n,
    }


def main():
    ft = os.path.join(ROOT, "realm", "filetests")
    n_written = 0
    for n in (1, 16, 256, 1024):
        for step, body in scale(n).items():
            write(os.path.join(ft, "z_scale_%04d_%s_filetest.gno" % (n, step)), "scale", body)
            n_written += 1

    # Random order: 48 postcards to 12 addressees, then picked up in a random order.
    out = os.path.join(ROOT, "evidence", "refund-error")
    eft = os.path.join(out, "filetests")
    os.makedirs(eft, exist_ok=True)
    random.seed(7)
    n = 48
    to = [random.randrange(12) for _ in range(n)]
    order = list(range(1, n + 1))
    random.shuffle(order)
    # postcard i comes from sender(i), so no sender reaches the per-inbox cap
    ops = [("post", to[i], i) for i in range(n)] + [("pickup", to[k - 1], k) for k in order]
    with open(os.path.join(out, "ops.txt"), "w") as f:
        f.write(repr(ops) + "\n")
    for k in range(len(ops) + 1):
        lines = []
        for op in ops[:k]:
            if op[0] == "post":
                lines.append("\tpost(cur, sender(%d), rcpt(%d))\n" % (op[2], op[1]))
            else:
                lines.append("\tpickUp(cur, rcpt(%d), %d)\n" % (op[1], op[2]))
        write(os.path.join(eft, "z_seq_%03d_filetest.gno" % k), "seq", "".join(lines))
        n_written += 1
    print("wrote", n_written, "filetests")


if __name__ == "__main__":
    sys.exit(main())
