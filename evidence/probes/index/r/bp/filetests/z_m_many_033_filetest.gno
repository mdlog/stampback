// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/bp"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	bp.LeaveM(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1bbbbbbbbbbbbbbbbbbbaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1cccccccccccccccccccaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1dddddddddddddddddddaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1fffffffffffffffffffaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1gggggggggggggggggggaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1jjjjjjjjjjjjjjjjjjjaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1kkkkkkkkkkkkkkkkkkkaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1mmmmmmmmmmmmmmmmmmmaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1nnnnnnnnnnnnnnnnnnnaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1pppppppppppppppppppaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1qqqqqqqqqqqqqqqqqqqaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1rrrrrrrrrrrrrrrrrrraaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1sssssssssssssssssssaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1tttttttttttttttttttaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1uuuuuuuuuuuuuuuuuuuaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1vvvvvvvvvvvvvvvvvvvaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1wwwwwwwwwwwwwwwwwwwaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1xxxxxxxxxxxxxxxxxxxaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1yyyyyyyyyyyyyyyyyyyaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1zzzzzzzzzzzzzzzzzzzaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g10000000000000000000aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g12222222222222222222aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g13333333333333333333aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g14444444444444444444aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g15555555555555555555aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g16666666666666666666aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g17777777777777777777aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g18888888888888888888aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g19999999999999999999aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveM(cross(cur), address("g1aaaaaaaaaaaaaaaaaaabbbbbbbbbbbbbbbbbbb"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 10007268

// Storage:
// gno.land/r/spike/bp: 84965
// gno.land/r/spike/probe: 0
