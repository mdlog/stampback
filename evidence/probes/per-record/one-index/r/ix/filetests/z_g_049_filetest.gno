// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/ix"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	ix.PostG(cross(cur), address("g1gggggggggggggggggggaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1dddddddddddddddddddaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1mmmmmmmmmmmmmmmmmmmaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1cccccccccccccccccccaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1kkkkkkkkkkkkkkkkkkkaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1cccccccccccccccccccaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1gggggggggggggggggggaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1lllllllllllllllllllaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1kkkkkkkkkkkkkkkkkkkaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1cccccccccccccccccccaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1cccccccccccccccccccaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1cccccccccccccccccccaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1kkkkkkkkkkkkkkkkkkkaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1lllllllllllllllllllaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1cccccccccccccccccccaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1mmmmmmmmmmmmmmmmmmmaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1mmmmmmmmmmmmmmmmmmmaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1lllllllllllllllllllaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1lllllllllllllllllllaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1lllllllllllllllllllaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1kkkkkkkkkkkkkkkkkkkaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1dddddddddddddddddddaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1fffffffffffffffffffaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1dddddddddddddddddddaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1kkkkkkkkkkkkkkkkkkkaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1cccccccccccccccccccaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1lllllllllllllllllllaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1fffffffffffffffffffaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1kkkkkkkkkkkkkkkkkkkaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1mmmmmmmmmmmmmmmmmmmaaaaaaaaaaaaaaaaaaa"), text)
	ix.PostG(cross(cur), address("g1dddddddddddddddddddaaaaaaaaaaaaaaaaaaa"), text)
	ix.PickG(cross(cur), address("g1fffffffffffffffffffaaaaaaaaaaaaaaaaaaa"), 39)
	println("ok")
}

// Output:
// ok

// Gas:
// 10229413

// Storage:
// gno.land/r/spike/ix: 33775
// gno.land/r/spike/probe: 0
