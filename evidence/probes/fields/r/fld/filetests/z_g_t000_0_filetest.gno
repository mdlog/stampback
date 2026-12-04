// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/fld"

const text = ""

func main(cur realm) {
	_ = fld.Render
	println("ok")
}

// Output:
// ok

// Gas:
// 33919

// Storage:
// gno.land/r/spike/probe: 0
