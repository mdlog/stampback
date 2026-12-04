// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/box"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	_ = box.Render
	println("ok")
}

// Output:
// ok

// Gas:
// 39085

// Storage:
// gno.land/r/spike/probe: 0
