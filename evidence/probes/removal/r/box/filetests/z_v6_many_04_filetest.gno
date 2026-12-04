// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/box"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	box.Leave6(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	box.Leave6(cross(cur), address("g1bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"), text)
	box.Leave6(cross(cur), address("g1cccccccccccccccccccccccccccccccccccccc"), text)
	box.Leave6(cross(cur), address("g1dddddddddddddddddddddddddddddddddddddd"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 869080

// Storage:
// gno.land/r/spike/box: 11531
// gno.land/r/spike/probe: 0
