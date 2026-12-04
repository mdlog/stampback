// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/bp"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	_ = bp.Render
	println("ok")
}

// Output:
// ok

// Gas:
// 33973

// Storage:
// gno.land/r/spike/probe: 0
