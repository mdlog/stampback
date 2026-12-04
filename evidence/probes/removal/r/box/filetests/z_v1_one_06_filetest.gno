// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/box"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	box.Leave1(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave1(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave1(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Pickup1(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), 2)
	box.Pickup1(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), 1)
	box.Pickup1(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), 3)
	println("ok")
}

// Output:
// ok

// Gas:
// 510970

// Storage:
// gno.land/r/spike/box: 20
// gno.land/r/spike/probe: 0
