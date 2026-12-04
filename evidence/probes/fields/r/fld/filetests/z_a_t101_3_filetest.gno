// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/fld"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	fld.LeaveA(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	fld.LeaveA(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	fld.LeaveA(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 306922

// Storage:
// gno.land/r/spike/fld: 3565
// gno.land/r/spike/probe: 0
