// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/bp"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	bp.LeaveK(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveK(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveK(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveK(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveK(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveK(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveK(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveK(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 1429862

// Storage:
// gno.land/r/spike/bp: 13415
// gno.land/r/spike/probe: 0
