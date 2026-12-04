// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/ix"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	_ = ix.Render
	println("ok")
}

// Output:
// ok

// Gas:
// 32110

// Storage:
// gno.land/r/spike/probe: 0
