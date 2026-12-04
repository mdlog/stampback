// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/fld"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain.Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain.Pull up a stool - this note is exactly here to measure how many bytes a short "

func main(cur realm) {
	fld.LeaveD(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	fld.LeaveD(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	fld.LeaveD(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 447790

// Storage:
// gno.land/r/spike/fld: 2583
// gno.land/r/spike/probe: 0
