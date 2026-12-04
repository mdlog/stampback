// Package stampspike is a throwaway probe: does the storage deposit paid by
// the writer really go to whoever deletes the bytes?
package stampspike

import "strconv"

type note struct {
	from address
	to   address
	text string
}

var (
	notes  = map[uint64]note{}
	nextID uint64
)

// Leave stores a note for `to`. The caller's transaction pays the deposit.
func Leave(cur realm, to address, text string) uint64 {
	if !cur.IsCurrent() {
		panic("invalid realm")
	}
	nextID++
	notes[nextID] = note{from: cur.Previous().Address(), to: to, text: text}
	return nextID
}

// Pickup deletes a note; only its addressee may do so.
func Pickup(cur realm, id uint64) {
	if !cur.IsCurrent() {
		panic("invalid realm")
	}
	n, ok := notes[id]
	if !ok {
		panic("no such note")
	}
	if n.to != cur.Previous().Address() {
		panic("not the addressee")
	}
	delete(notes, id)
}

func Render(_ string) string {
	return "notes: " + strconv.Itoa(len(notes))
}
