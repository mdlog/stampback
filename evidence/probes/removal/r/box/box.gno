// Package box is a throwaway probe: how many bytes does a note cost, and how
// many come back when it is removed, under several storage layouts.
package box

import (
	"strconv"

	"gno.land/p/nt/avl/v0"
)

type note struct {
	id    uint64
	from  string
	text  string
	sent  int64
	drink int64
}

var nextID uint64

func mk(cur realm, text string) note {
	nextID++
	return note{id: nextID, from: string(cur.Previous().Address()), text: text, sent: 1700000000, drink: 0}
}

type inbox struct {
	notes []note
}

// ---- V1: avl[addr] -> *inbox{[]note}; removal rebuilds an exact-size slice.
var t1 avl.Tree

func Leave1(cur realm, to address, text string) uint64 {
	n := mk(cur, text)
	ib, _ := t1.Get(string(to)).(*inbox)
	if ib == nil {
		ib = &inbox{}
		t1.Set(string(to), ib)
	}
	ib.notes = append(ib.notes, n)
	return n.id
}

func Pickup1(cur realm, to address, id uint64) {
	ib := t1.Get(string(to)).(*inbox)
	if len(ib.notes) == 1 && ib.notes[0].id == id {
		t1.Remove(string(to))
		return
	}
	out := make([]note, 0, len(ib.notes)-1)
	for _, n := range ib.notes {
		if n.id != id {
			out = append(out, n)
		}
	}
	ib.notes = out
}

// ---- V2: same shape; removal shifts in place and zeroes the tail slot.
var t2 avl.Tree

func Leave2(cur realm, to address, text string) uint64 {
	n := mk(cur, text)
	ib, _ := t2.Get(string(to)).(*inbox)
	if ib == nil {
		ib = &inbox{}
		t2.Set(string(to), ib)
	}
	ib.notes = append(ib.notes, n)
	return n.id
}

func Pickup2(cur realm, to address, id uint64) {
	ib := t2.Get(string(to)).(*inbox)
	for i := range ib.notes {
		if ib.notes[i].id == id {
			copy(ib.notes[i:], ib.notes[i+1:])
			ib.notes[len(ib.notes)-1] = note{}
			ib.notes = ib.notes[:len(ib.notes)-1]
			break
		}
	}
	if len(ib.notes) == 0 {
		t2.Remove(string(to))
	}
}

// ---- V3: same shape; naive append-shift (tail slot keeps the stale note).
var t3 avl.Tree

func Leave3(cur realm, to address, text string) uint64 {
	n := mk(cur, text)
	ib, _ := t3.Get(string(to)).(*inbox)
	if ib == nil {
		ib = &inbox{}
		t3.Set(string(to), ib)
	}
	ib.notes = append(ib.notes, n)
	return n.id
}

func Pickup3(cur realm, to address, id uint64) {
	ib := t3.Get(string(to)).(*inbox)
	for i := range ib.notes {
		if ib.notes[i].id == id {
			ib.notes = append(ib.notes[:i], ib.notes[i+1:]...)
			break
		}
	}
	if len(ib.notes) == 0 {
		t3.Remove(string(to))
	}
}

// ---- V4: avl[addr] -> []note stored directly as the node value.
var t4 avl.Tree

func Leave4(cur realm, to address, text string) uint64 {
	n := mk(cur, text)
	ns, _ := t4.Get(string(to)).([]note)
	t4.Set(string(to), append(ns, n))
	return n.id
}

func Pickup4(cur realm, to address, id uint64) {
	ns := t4.Get(string(to)).([]note)
	if len(ns) == 1 && ns[0].id == id {
		t4.Remove(string(to))
		return
	}
	out := make([]note, 0, len(ns)-1)
	for _, n := range ns {
		if n.id != id {
			out = append(out, n)
		}
	}
	t4.Set(string(to), out)
}

// ---- V5: one avl node per note, key "<to>/<id>", value is the note struct.
var t5 avl.Tree

func key(to address, id uint64) string {
	s := strconv.FormatUint(id, 10)
	for len(s) < 10 {
		s = "0" + s
	}
	return string(to) + "/" + s
}

func Leave5(cur realm, to address, text string) uint64 {
	n := mk(cur, text)
	t5.Set(key(to, n.id), n)
	return n.id
}

func Pickup5(cur realm, to address, id uint64) {
	t5.Remove(key(to, id))
}

// ---- V6: one avl node per note, value is a pointer to the note.
var t6 avl.Tree

func Leave6(cur realm, to address, text string) uint64 {
	n := mk(cur, text)
	t6.Set(key(to, n.id), &n)
	return n.id
}

func Pickup6(cur realm, to address, id uint64) {
	t6.Remove(key(to, id))
}

// ---- V7: native map[address][]note (bounded-map baseline).
var m7 = map[address][]note{}

func Leave7(cur realm, to address, text string) uint64 {
	n := mk(cur, text)
	m7[to] = append(m7[to], n)
	return n.id
}

func Pickup7(cur realm, to address, id uint64) {
	ns := m7[to]
	if len(ns) == 1 && ns[0].id == id {
		delete(m7, to)
		return
	}
	out := make([]note, 0, len(ns)-1)
	for _, n := range ns {
		if n.id != id {
			out = append(out, n)
		}
	}
	m7[to] = out
}

func Render(_ string) string { return "" }
