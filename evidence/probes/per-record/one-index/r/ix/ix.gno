// Package ix is a throwaway probe: per-postcard charge vs refund for
// per-inbox packed slices and for one flat AVL tree.
package ix

import (
	"strconv"
	"strings"

	"gno.land/p/nt/avl/v0"
)

var nextID uint64

func pad(n uint64) string {
	s := strconv.FormatUint(n, 10)
	for len(s) < 10 {
		s = "0" + s
	}
	return s
}

// ---- E: avl[to] -> []string (packed "id|from|exp|text"), exact-size rebuild on removal.
var eBox avl.Tree

func PostE(cur realm, to address, text string) {
	nextID++
	ns, _ := eBox.Get(string(to)).([]string)
	rec := pad(nextID) + "|" + string(cur.Previous().Address()) + "|1700000000|" + text
	out := make([]string, len(ns)+1)
	copy(out, ns)
	out[len(ns)] = rec
	eBox.Set(string(to), out)
}

func PickE(cur realm, to address, n uint64) {
	ns := eBox.Get(string(to)).([]string)
	if len(ns) == 1 {
		eBox.Remove(string(to))
		return
	}
	pre := pad(n) + "|"
	out := make([]string, 0, len(ns)-1)
	for _, r := range ns {
		if !strings.HasPrefix(r, pre) {
			out = append(out, r)
		}
	}
	eBox.Set(string(to), out)
}

// ---- F: one flat avl keyed to/id -> packed "from|exp|text".
var fOne avl.Tree

func PostF(cur realm, to address, text string) {
	nextID++
	fOne.Set(string(to)+"/"+pad(nextID), string(cur.Previous().Address())+"|1700000000|"+text)
}

func PickF(cur realm, to address, n uint64) {
	fOne.Remove(string(to) + "/" + pad(n))
}

// ---- G: E plus a per-sender counter map (address -> int) for a sent-view summary.
var gBox avl.Tree
var gSent = map[string]int{}

func PostG(cur realm, to address, text string) {
	nextID++
	from := string(cur.Previous().Address())
	ns, _ := gBox.Get(string(to)).([]string)
	rec := pad(nextID) + "|" + from + "|1700000000|" + text
	out := make([]string, len(ns)+1)
	copy(out, ns)
	out[len(ns)] = rec
	gBox.Set(string(to), out)
	gSent[from]++
}

func PickG(cur realm, to address, n uint64) {
	ns := gBox.Get(string(to)).([]string)
	pre := pad(n) + "|"
	var from string
	out := make([]string, 0, len(ns)-1)
	for _, r := range ns {
		if strings.HasPrefix(r, pre) {
			from = r[11:51]
			continue
		}
		out = append(out, r)
	}
	if len(out) == 0 {
		gBox.Remove(string(to))
	} else {
		gBox.Set(string(to), out)
	}
	gSent[from]--
	if gSent[from] == 0 {
		delete(gSent, from)
	}
}

func Render(_ string) string { return "" }
