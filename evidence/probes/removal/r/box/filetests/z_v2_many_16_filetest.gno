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
	box.Pickup2(cross(cur), address("g1bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"), 2)
	box.Pickup2(cross(cur), address("g1cccccccccccccccccccccccccccccccccccccc"), 3)
	box.Pickup2(cross(cur), address("g1dddddddddddddddddddddddddddddddddddddd"), 4)
	box.Pickup2(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"), 5)
	box.Pickup2(cross(cur), address("g1ffffffffffffffffffffffffffffffffffffff"), 6)
	box.Pickup2(cross(cur), address("g1gggggggggggggggggggggggggggggggggggggg"), 7)
	box.Pickup2(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhh"), 8)
	println("ok")
}

// Output:
// ok

// Gas:
// 2606963

// Storage:
// gno.land/r/spike/box: 23
// gno.land/r/spike/probe: 0
