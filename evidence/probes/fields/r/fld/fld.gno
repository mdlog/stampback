// Package fld is a throwaway probe: what does each struct field cost in bytes?
package fld

import (
	"strconv"

	"gno.land/p/nt/avl/v0"
)

var nextID uint64

// ---- A: five fields.
type n5 struct {
	id    uint64
	from  string
	text  string
	sent  int64
	drink int64
}

var ta avl.Tree

func LeaveA(cur realm, to address, text string) {
	nextID++
	ns, _ := ta.Get(string(to)).([]n5)
	ta.Set(string(to), append(ns, n5{nextID, string(cur.Previous().Address()), text, 1700000000, 0}))
}

// ---- B: four fields (no drink).
type n4 struct {
	id   uint64
	from string
	text string
	sent int64
}

var tb avl.Tree

func LeaveB(cur realm, to address, text string) {
	nextID++
	ns, _ := tb.Get(string(to)).([]n4)
	tb.Set(string(to), append(ns, n4{nextID, string(cur.Previous().Address()), text, 1700000000}))
}

// ---- C: three fields.
type n3 struct {
	id   uint64
	from string
	text string
}

var tc avl.Tree

func LeaveC(cur realm, to address, text string) {
	nextID++
	ns, _ := tc.Get(string(to)).([]n3)
	tc.Set(string(to), append(ns, n3{nextID, string(cur.Previous().Address()), text}))
}

// ---- D: one packed string per note in a []string.
var td avl.Tree

func LeaveD(cur realm, to address, text string) {
	nextID++
	ns, _ := td.Get(string(to)).([]string)
	rec := strconv.FormatUint(nextID, 10) + "|" + string(cur.Previous().Address()) + "|1700000000|0|" + text
	td.Set(string(to), append(ns, rec))
}

// ---- E: five fields, from typed as address.
type n5a struct {
	id    uint64
	from  address
	text  string
	sent  int64
	drink int64
}

var te avl.Tree

func LeaveE(cur realm, to address, text string) {
	nextID++
	ns, _ := te.Get(string(to)).([]n5a)
	te.Set(string(to), append(ns, n5a{nextID, cur.Previous().Address(), text, 1700000000, 0}))
}

// ---- F: five fields, non-zero drink (does a zero int cost less than a non-zero one?).
var tf avl.Tree

func LeaveF(cur realm, to address, text string) {
	nextID++
	ns, _ := tf.Get(string(to)).([]n5)
	tf.Set(string(to), append(ns, n5{nextID, string(cur.Previous().Address()), text, 1700000000, 2500000}))
}

// ---- G: two parallel packed slices inside one struct value (meta string + text string).
type n2 struct {
	meta string
	text string
}

var tg avl.Tree

func LeaveG(cur realm, to address, text string) {
	nextID++
	ns, _ := tg.Get(string(to)).([]n2)
	meta := strconv.FormatUint(nextID, 10) + "|" + string(cur.Previous().Address()) + "|1700000000|0"
	tg.Set(string(to), append(ns, n2{meta, text}))
}

func Render(_ string) string { return "" }
