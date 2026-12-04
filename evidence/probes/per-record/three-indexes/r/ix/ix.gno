// Package ix is a throwaway probe: per-operation storage charge and refund
// for a postcard store with three indexes (by id, by addressee, by sender).
package ix

import (
	"strconv"

	"gno.land/p/nt/avl/v0"
	"gno.land/p/nt/bptree/v0"
)

var nextID uint64

func pad(n uint64) string {
	s := strconv.FormatUint(n, 10)
	for len(s) < 10 {
		s = "0" + s
	}
	return s
}

// ---- B: bptree primary id -> packed, plus bptree indexes to/id and from/id (value: "").
var bPrim, bTo, bFrom bptree.BPTree

func PostB(cur realm, to address, text string) {
	nextID++
	id := pad(nextID)
	from := string(cur.Previous().Address())
	bPrim.Set(id, string(to)+"|"+from+"|1700000000|"+text)
	bTo.Set(string(to)+"/"+id, "")
	bFrom.Set(from+"/"+id, "")
}

func PickB(cur realm, to address, n uint64) {
	id := pad(n)
	v := bPrim.Get(id).(string)
	from := v[41:81]
	bPrim.Remove(id)
	bTo.Remove(string(to) + "/" + id)
	bFrom.Remove(from + "/" + id)
}

// ---- C: bptree primary + to-index only (sender view not indexed).
var cPrim, cTo bptree.BPTree

func PostC(cur realm, to address, text string) {
	nextID++
	id := pad(nextID)
	cPrim.Set(id, string(to)+"|"+string(cur.Previous().Address())+"|1700000000|"+text)
	cTo.Set(string(to)+"/"+id, "")
}

func PickC(cur realm, to address, n uint64) {
	id := pad(n)
	cPrim.Remove(id)
	cTo.Remove(string(to) + "/" + id)
}

// ---- A: avl primary + avl to-index + avl from-index.
var aPrim, aTo, aFrom avl.Tree

func PostA(cur realm, to address, text string) {
	nextID++
	id := pad(nextID)
	from := string(cur.Previous().Address())
	aPrim.Set(id, string(to)+"|"+from+"|1700000000|"+text)
	aTo.Set(string(to)+"/"+id, "")
	aFrom.Set(from+"/"+id, "")
}

func PickA(cur realm, to address, n uint64) {
	id := pad(n)
	v := aPrim.Get(id).(string)
	from := v[41:81]
	aPrim.Remove(id)
	aTo.Remove(string(to) + "/" + id)
	aFrom.Remove(from + "/" + id)
}

// ---- D: single bptree keyed to/id -> packed (from, exp, text); no other index.
var dOne bptree.BPTree

func PostD(cur realm, to address, text string) {
	nextID++
	dOne.Set(string(to)+"/"+pad(nextID), string(cur.Previous().Address())+"|1700000000|"+text)
}

func PickD(cur realm, to address, n uint64) {
	dOne.Remove(string(to) + "/" + pad(n))
}

func Render(_ string) string { return "" }
