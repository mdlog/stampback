// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/fld"

const text = ""

func main(cur realm) {
	fld.LeaveF(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 180044

// Storage:
// gno.land/r/spike/fld: 2012
// gno.land/r/spike/probe: 0
