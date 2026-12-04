// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/ix"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	ix.PostD(cross(cur), address("g1gggggggggggggggggggaaaaaaaaaaaaaaaaaaa"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 377572

// Storage:
// gno.land/r/spike/ix: 5119
// gno.land/r/spike/probe: 0
