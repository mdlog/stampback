// Package bp is a throwaway probe: B+ tree vs AVL as the index for addressed notes.
package bp

import (
	"strconv"

	"gno.land/p/nt/avl/v0"
	"gno.land/p/nt/bptree/v0"
)

type note struct {
	id    uint64
	from  string
	text  string
	sent  int64
	drink int64
}

var nextID uint64

func key(to address, id uint64) string {
	s := strconv.FormatUint(id, 10)
	for len(s) < 10 {
		s = "0" + s
	}
	return string(to) + "/" + s
}

func packed(cur realm, text string) string {
	return string(cur.Previous().Address()) + "|1700000000|0|" + text
}

// ---- H: bptree[addr] -> []note
var th bptree.BPTree

func LeaveH(cur realm, to address, text string) {
	nextID++
	ns, _ := th.Get(string(to)).([]note)
	th.Set(string(to), append(ns, note{nextID, string(cur.Previous().Address()), text, 1700000000, 0}))
}

func PickupH(cur realm, to address, id uint64) {
	ns := th.Get(string(to)).([]note)
	if len(ns) == 1 {
		th.Remove(string(to))
		return
	}
	out := make([]note, 0, len(ns)-1)
	for _, n := range ns {
		if n.id != id {
			out = append(out, n)
		}
	}
	th.Set(string(to), out)
}

// ---- J: one flat bptree, key "<to>/<id>" -> packed string
var tj bptree.BPTree

func LeaveJ(cur realm, to address, text string) {
	nextID++
	tj.Set(key(to, nextID), packed(cur, text))
}

func PickupJ(cur realm, to address, id uint64) {
	tj.Remove(key(to, id))
}

// ---- K: one flat bptree, key "<to>/<id>" -> note struct value
var tk bptree.BPTree

func LeaveK(cur realm, to address, text string) {
	nextID++
	tk.Set(key(to, nextID), note{nextID, string(cur.Previous().Address()), text, 1700000000, 0})
}

func PickupK(cur realm, to address, id uint64) {
	tk.Remove(key(to, id))
}

// ---- L: one flat avl, key "<to>/<id>" -> packed string (for comparison with J)
var tl avl.Tree

func LeaveL(cur realm, to address, text string) {
	nextID++
	tl.Set(key(to, nextID), packed(cur, text))
}

func PickupL(cur realm, to address, id uint64) {
	tl.Remove(key(to, id))
}

// ---- M: avl[addr] -> []string packed (for comparison with H)
var tm avl.Tree

func LeaveM(cur realm, to address, text string) {
	nextID++
	ns, _ := tm.Get(string(to)).([]string)
	tm.Set(string(to), append(ns, strconv.FormatUint(nextID, 10)+"|"+packed(cur, text)))
}

func PickupM(cur realm, to address, id uint64) {
	ns := tm.Get(string(to)).([]string)
	if len(ns) == 1 {
		tm.Remove(string(to))
		return
	}
	pre := strconv.FormatUint(id, 10) + "|"
	out := make([]string, 0, len(ns)-1)
	for _, n := range ns {
		if len(n) < len(pre) || n[:len(pre)] != pre {
			out = append(out, n)
		}
	}
	tm.Set(string(to), out)
}

func Render(_ string) string { return "" }
