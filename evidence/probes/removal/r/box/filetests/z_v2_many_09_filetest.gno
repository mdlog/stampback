// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/box"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	box.Leave2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave2(cross(cur), address("g1bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"), text)
	box.Leave2(cross(cur), address("g1cccccccccccccccccccccccccccccccccccccc"), text)
	box.Leave2(cross(cur), address("g1dddddddddddddddddddddddddddddddddddddd"), text)
	box.Leave2(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"), text)
	box.Leave2(cross(cur), address("g1ffffffffffffffffffffffffffffffffffffff"), text)
	box.Leave2(cross(cur), address("g1gggggggggggggggggggggggggggggggggggggg"), text)
	box.Leave2(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhh"), text)
	box.Pickup2(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), 1)
	println("ok")
}

// Output:
// ok

// Gas:
// 1822743

// Storage:
// gno.land/r/spike/box: 25990
// gno.land/r/spike/probe: 0
