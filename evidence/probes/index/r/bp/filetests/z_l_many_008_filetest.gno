// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/bp"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	bp.LeaveL(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1bbbbbbbbbbbbbbbbbbbaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1cccccccccccccccccccaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1dddddddddddddddddddaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1fffffffffffffffffffaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1gggggggggggggggggggaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhaaaaaaaaaaaaaaaaaaa"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 1821932

// Storage:
// gno.land/r/spike/bp: 16922
// gno.land/r/spike/probe: 0
