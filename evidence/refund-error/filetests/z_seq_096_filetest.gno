// PKGPATH: gno.land/r/test/seq
package seq

import (
	"strconv"
	"testing"

	"gno.land/p/nt/testutils/v0"
	stampback "gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1"
)

var text = "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"

func rcpt(i int) address   { return testutils.TestAddress("rcpt-" + strconv.Itoa(i)) }
func sender(i int) address { return testutils.TestAddress("sender-" + strconv.Itoa(i)) }

func post(cur realm, from, to address) uint64 {
	testing.SetRealm(testing.NewUserRealm(from))
	return stampback.Post(cross(cur), to, text, 1)
}

func pickUp(cur realm, to address, id uint64) {
	testing.SetRealm(testing.NewUserRealm(to))
	stampback.PickUp(cross(cur), id)
}

func main(cur realm) {
	post(cur, sender(0), rcpt(5))
	post(cur, sender(1), rcpt(2))
	post(cur, sender(2), rcpt(6))
	post(cur, sender(3), rcpt(10))
	post(cur, sender(4), rcpt(0))
	post(cur, sender(5), rcpt(1))
	post(cur, sender(6), rcpt(8))
	post(cur, sender(7), rcpt(1))
	post(cur, sender(8), rcpt(5))
	post(cur, sender(9), rcpt(9))
	post(cur, sender(10), rcpt(0))
	post(cur, sender(11), rcpt(8))
	post(cur, sender(12), rcpt(3))
	post(cur, sender(13), rcpt(0))
	post(cur, sender(14), rcpt(1))
	post(cur, sender(15), rcpt(6))
	post(cur, sender(16), rcpt(6))
	post(cur, sender(17), rcpt(1))
	post(cur, sender(18), rcpt(3))
	post(cur, sender(19), rcpt(1))
	post(cur, sender(20), rcpt(8))
	post(cur, sender(21), rcpt(6))
	post(cur, sender(22), rcpt(0))
	post(cur, sender(23), rcpt(9))
	post(cur, sender(24), rcpt(1))
	post(cur, sender(25), rcpt(3))
	post(cur, sender(26), rcpt(10))
	post(cur, sender(27), rcpt(10))
	post(cur, sender(28), rcpt(9))
	post(cur, sender(29), rcpt(0))
	post(cur, sender(30), rcpt(9))
	post(cur, sender(31), rcpt(9))
	post(cur, sender(32), rcpt(6))
	post(cur, sender(33), rcpt(0))
	post(cur, sender(34), rcpt(3))
	post(cur, sender(35), rcpt(0))
	post(cur, sender(36), rcpt(8))
	post(cur, sender(37), rcpt(2))
	post(cur, sender(38), rcpt(4))
	post(cur, sender(39), rcpt(6))
	post(cur, sender(40), rcpt(2))
	post(cur, sender(41), rcpt(8))
	post(cur, sender(42), rcpt(1))
	post(cur, sender(43), rcpt(9))
	post(cur, sender(44), rcpt(4))
	post(cur, sender(45), rcpt(8))
	post(cur, sender(46), rcpt(10))
	post(cur, sender(47), rcpt(2))
	pickUp(cur, rcpt(4), 39)
	pickUp(cur, rcpt(1), 18)
	pickUp(cur, rcpt(6), 33)
	pickUp(cur, rcpt(5), 1)
	pickUp(cur, rcpt(1), 43)
	pickUp(cur, rcpt(10), 47)
	pickUp(cur, rcpt(0), 34)
	pickUp(cur, rcpt(1), 25)
	pickUp(cur, rcpt(6), 22)
	pickUp(cur, rcpt(8), 42)
	pickUp(cur, rcpt(5), 9)
	pickUp(cur, rcpt(9), 44)
	pickUp(cur, rcpt(2), 2)
	pickUp(cur, rcpt(1), 20)
	pickUp(cur, rcpt(6), 40)
	pickUp(cur, rcpt(9), 29)
	pickUp(cur, rcpt(0), 11)
	pickUp(cur, rcpt(6), 16)
	pickUp(cur, rcpt(6), 17)
	pickUp(cur, rcpt(10), 27)
	pickUp(cur, rcpt(9), 31)
	pickUp(cur, rcpt(6), 3)
	pickUp(cur, rcpt(3), 26)
	pickUp(cur, rcpt(0), 23)
	pickUp(cur, rcpt(1), 6)
	pickUp(cur, rcpt(1), 8)
	pickUp(cur, rcpt(9), 10)
	pickUp(cur, rcpt(8), 12)
	pickUp(cur, rcpt(1), 15)
	pickUp(cur, rcpt(4), 45)
	pickUp(cur, rcpt(3), 19)
	pickUp(cur, rcpt(0), 30)
	pickUp(cur, rcpt(8), 21)
	pickUp(cur, rcpt(10), 28)
	pickUp(cur, rcpt(3), 35)
	pickUp(cur, rcpt(9), 32)
	pickUp(cur, rcpt(0), 14)
	pickUp(cur, rcpt(10), 4)
	pickUp(cur, rcpt(8), 46)
	pickUp(cur, rcpt(0), 5)
	pickUp(cur, rcpt(0), 36)
	pickUp(cur, rcpt(2), 48)
	pickUp(cur, rcpt(9), 24)
	pickUp(cur, rcpt(3), 13)
	pickUp(cur, rcpt(2), 41)
	pickUp(cur, rcpt(8), 37)
	pickUp(cur, rcpt(2), 38)
	pickUp(cur, rcpt(8), 7)
	println("ok")
}

// Output:
// ok

// Gas:
// 381001714

// Storage:
// gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1: 37
// gno.land/r/test/seq: 0
