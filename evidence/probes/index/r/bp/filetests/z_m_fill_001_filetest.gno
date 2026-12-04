// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/bp"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	bp.LeaveM(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 318054

// Storage:
// gno.land/r/spike/bp: 1600
// gno.land/r/spike/probe: 0
