// PKGPATH: gno.land/r/spike/probe
package probe

import "gno.land/r/spike/bp"

const text = "Pull up a stool - this note is exactly here to measure how many bytes a short message costs on chain."

func main(cur realm) {
	bp.LeaveL(cross(cur), address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1bbbbbbbbbbbbbbbbbbbaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1cccccccccccccccccccaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1dddddddddddddddddddaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1eeeeeeeeeeeeeeeeeeeaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1fffffffffffffffffffaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1gggggggggggggggggggaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1hhhhhhhhhhhhhhhhhhhaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1jjjjjjjjjjjjjjjjjjjaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1kkkkkkkkkkkkkkkkkkkaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1mmmmmmmmmmmmmmmmmmmaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1nnnnnnnnnnnnnnnnnnnaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1pppppppppppppppppppaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1qqqqqqqqqqqqqqqqqqqaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1rrrrrrrrrrrrrrrrrrraaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1sssssssssssssssssssaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1tttttttttttttttttttaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1uuuuuuuuuuuuuuuuuuuaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1vvvvvvvvvvvvvvvvvvvaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1wwwwwwwwwwwwwwwwwwwaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1xxxxxxxxxxxxxxxxxxxaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1yyyyyyyyyyyyyyyyyyyaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1zzzzzzzzzzzzzzzzzzzaaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g10000000000000000000aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g12222222222222222222aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g13333333333333333333aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g14444444444444444444aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g15555555555555555555aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g16666666666666666666aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g17777777777777777777aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g18888888888888888888aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g19999999999999999999aaaaaaaaaaaaaaaaaaa"), text)
	bp.LeaveL(cross(cur), address("g1aaaaaaaaaaaaaaaaaaabbbbbbbbbbbbbbbbbbb"), text)
	println("ok")
}

// Output:
// ok

// Gas:
// 9850698

// Storage:
// gno.land/r/spike/bp: 73362
// gno.land/r/spike/probe: 0
