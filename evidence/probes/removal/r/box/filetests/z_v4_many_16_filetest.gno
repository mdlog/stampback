// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/box"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	box.Leave4(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave4(cross(cur), address("g1bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"), text)
	box.Leave4(cross(cur), address("g1cccccccccccccccccccccccccccccccccccccc"), text)
	box.Leave4(cross(cur), address("g1dddddddddddddddddddddddddddddddddddddd"), text)
	box.Leave4(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"), text)
	box.Leave4(cross(cur), address("g1ffffffffffffffffffffffffffffffffffffff"), text)
	box.Leave4(cross(cur), address("g1gggggggggggggggggggggggggggggggggggggg"), text)
	box.Leave4(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhh"), text)
	box.Pickup4(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), 1)
	box.Pickup4(cross(cur), address("g1bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"), 2)
	box.Pickup4(cross(cur), address("g1cccccccccccccccccccccccccccccccccccccc"), 3)
	box.Pickup4(cross(cur), address("g1dddddddddddddddddddddddddddddddddddddd"), 4)
	box.Pickup4(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"), 5)
	box.Pickup4(cross(cur), address("g1ffffffffffffffffffffffffffffffffffffff"), 6)
	box.Pickup4(cross(cur), address("g1gggggggggggggggggggggggggggggggggggggg"), 7)
	box.Pickup4(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhh"), 8)
	println("ok")
}

// Output:
// ok

// Gas:
// 2449446

// Storage:
// gno.land/r/spike/box: 20
// gno.land/r/spike/probe: 0
