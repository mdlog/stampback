// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/fld"

const text = ""

func main(cur realm) {
	fld.LeaveE(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 179690

// Storage:
// gno.land/r/spike/fld: 2023
// gno.land/r/spike/probe: 0
