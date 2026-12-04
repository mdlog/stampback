// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/bp"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	bp.LeaveM(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1bbbbbbbbbbbbbbbbbbbaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1cccccccccccccccccccaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1dddddddddddddddddddaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1fffffffffffffffffffaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1gggggggggggggggggggaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhaaaaaaaaaaaaaaaaaaa"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 1714310

// Storage:
// gno.land/r/spike/bp: 19717
// gno.land/r/spike/probe: 0
