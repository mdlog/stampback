// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/box"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Pickup2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), 1)
	println("ok")
}

// Output:
// ok

// Gas:
// 1507000

// Storage:
// gno.land/r/spike/box: 13639
// gno.land/r/spike/probe: 0
