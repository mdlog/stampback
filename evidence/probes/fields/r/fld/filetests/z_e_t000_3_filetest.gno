// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/fld"

const text = ""

func main(cur realm) {
	fld.LeaveE(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	fld.LeaveE(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	fld.LeaveE(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 303790

// Storage:
// gno.land/r/spike/fld: 3279
// gno.land/r/spike/probe: 0
