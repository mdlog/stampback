// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/fld"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain.Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain.Pull up a stool - this note is exactly here to measure how many bytes a short "

func main(cur realm) {
	fld.LeaveG(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	fld.LeaveG(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	fld.LeaveG(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 457672

// Storage:
// gno.land/r/spike/fld: 3803
// gno.land/r/spike/probe: 0
