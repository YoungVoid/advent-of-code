package day08

import "core:strconv"
import "core:strings"
import "core:math"
import "core:bytes"
import "core:fmt"
import "core:os"
import "core:time"

VERBOSE_DEBUG :: false

main :: proc() {

	inputfile: string
	for inputfile in os.args[1:] {
		fmt.println("Start of File: ", inputfile)
		start_time := time.tick_now()

		answer := getAnswer(inputfile)

		fmt.printfln("Answer: %s", answer)

		elapsed := time.tick_since(start_time)
		fmt.println("Runtime (s): ", elapsed)
	}
}

getAnswer :: proc(inputfile: string) -> (answer: string) {
	input := getInput(inputfile)
	fmt.println(input)
	seed: string 
	start, length, end: int
	for line in strings.split(input, "\n") {
		parts := strings.split(line, ": ")
		if parts[0] == "Seed" {
			seed = string(parts[1])
		} else if parts[0] == "Password start" {
			start, _ = strconv.parse_int(parts[1], 10)
			start += 100000000000000
		} else if parts[0] == "Password length" {
			length, _ = strconv.parse_int(parts[1], 10)
			end = start + length
		}
	}

	fmt.println("Seed -> ", seed)
	fmt.println("Start -> ", start)
	fmt.println("End -> ", end)
	answer = getString(seed, start, end)

	// if true {
		
		// val := getString("abcde", 1, 2)
		// fmt.println("Expected: b\nGot     :", val)

		// val := getString("abcde", 12, 16)
		// fmt.println("Expected: caed\nGot     :", val)

		// val := getString("abcde", 11, 16)
		// fmt.println("Expected: ccaed\nGot     :", val)

		// example 60 8
		// val := getString("abcde", 60, 68)
		// fmt.println("Expected: dceacbed\nGot     :", val)
		// return 0
	// }

	return answer
}

getInput :: proc(filename: string) -> string {
	buffer: []byte
	err: os.Error
	buffer, err = os.read_entire_file(filename, context.allocator)
	if err != nil {
		return ""
	}
	buffer = bytes.trim_right(buffer, []byte{'\n'})
	return string(buffer)
}

// Triangular Number is a number which is the sum of all numbers up to n
// n=3 means 1 + 2 + 3 = 6
// f(n) = n(n+1)/2
getTriangularNumber :: proc(n: int) -> (x: int){
	return (n * (n + 1)) / 2
}

// Check if a number is Triangular
// does sqrt(1+8x) result in whole number
isTriangularNumber :: proc(x: f32) -> bool {
	num := math.sqrt(1+8*x)
	return num == f32(cast(int)num) // check if whole number
}
// Inverse Triangular Number is when you have the Triangular Number and you want to get n
// Quadratic formula is used, negative thrown out (since it has to be positive)
// n = (-1 + sqrt(1+8x))/2
// Part 2 Note: Apparently f64 is important here because the loss in precision on f32
//   causes a rounding error, which will result in a downstream array out of index error
getInverseTriangularNumber :: proc(x: f64) -> (n: int, remainder: int){
	n = int(math.ceil((-1 + math.sqrt(1+8*x))/2))
	remainder = int(x) - getTriangularNumber(n)
	return n, remainder
}


// start and end means the string positions (seed included), but they start at digit 1
// this is so that they pair well with the TriangularNumber functions
// getString("abcde", 5, 6) means point at the e
connected_string :: struct {
	start: int,
	end: int,
	inverseTriangularNumber: int, // the step to generate it
	first_remainder: int,               // the offset for where it starts
}
depth := 0
getString :: proc(seed: string, start: int, end: int) -> string {
	if start == end do return ""
	depth +=1
	defer depth -=1
	if VERBOSE_DEBUG do printDepth()
	if VERBOSE_DEBUG do fmt.printfln("[GET] getString(\"%s\", %d, %d)", seed, start, end)

	val: string
	if start <= len(seed) {
		assert(start >= 0, "Start not >= 0")
		val = seed[start-1:min(end-1, len(seed))]
		if end > len(seed) {
			valEnd := getString(seed, len(seed)+1, end)
			val, _ = strings.concatenate([]string{val, valEnd})
		}
		if VERBOSE_DEBUG do printDepth()
		if VERBOSE_DEBUG do fmt.println("Returning early: ", val)
		return val
		// return "*"
	}
	// TODO: if start -> end over the seed boundary
	

	steps := getConnectedStrings(seed, start, end)
	defer delete_dynamic_array(steps)

	for step, i in steps {
		retrievedVal := strings.reverse(getString(seed, step.inverseTriangularNumber, 2*step.inverseTriangularNumber))

		startPos := len(retrievedVal) - (step.end - step.start)
		if i == 0 { // only on first iter...
			// assert(startPos >= 0 && len(steps) > 1, "Start Pos is not supposed to be negative, only last in iteration should be possibly negative")
			startPos = step.inverseTriangularNumber-1 - abs(step.first_remainder)
		} else {
			startPos = 0
		}
		// if startPos < 0 do startPos = 0
		if VERBOSE_DEBUG do printDepth()
		if VERBOSE_DEBUG do fmt.println("conc: ", len(retrievedVal),step.end, step.start, startPos)
		// val, _ = strings.concatenate([]string{retrievedVal[startPos:], val})
		val, _ = strings.concatenate([]string{val,retrievedVal[startPos:startPos+(step.end-step.start)]})
		if VERBOSE_DEBUG do printDepth()
		if VERBOSE_DEBUG do fmt.printfln("<%d> Start-End [%d:%d] InverseTriangularNumber (%d:%d) Retrieved (%s) Value (%s)", i, step.start, step.end, step.inverseTriangularNumber, step.first_remainder, retrievedVal, retrievedVal[startPos:])

		// if step.end - step.start == step.inverseTriangularNumber {
		// 	val, _ = strings.concatenate([]string{val, retrievedVal})
		// }
	}




	if VERBOSE_DEBUG do printDepth()
	if VERBOSE_DEBUG do fmt.println("Returning late:", val)
	return val
}

printDepth :: proc() {
	fmt.printf("%d  ", depth)
	for _ in 1..<depth {
		fmt.print("    ")
	}

}
getConnectedStrings :: proc(seed: string, start: int, end: int) -> [dynamic]connected_string {
	connected_strings: [dynamic]connected_string

	cur_start := start
	cur_n := -1
	cur_r_start := 99
	connection: connected_string
	n, r : int
	for i in start..<end {
		n, r = getInverseTriangularNumber(f64(i - len(seed))) // +1 since tri not start at 0
		if VERBOSE_DEBUG do fmt.println("[STEP] ", i, len(seed), n, r)
		if cur_n == -1 {
			cur_n = n
		}
		if cur_r_start == 99 do cur_r_start = r
		if n != cur_n {
			connection = connected_string{
				start = cur_start,
				end = i,
				inverseTriangularNumber = cur_n,
				first_remainder = cur_r_start,
			}
			cur_start = i
			cur_n = n
			cur_r_start = r
			append(&connected_strings, connection)
		}
	}
	connection = connected_string{
		start = cur_start,
		end = end,
		inverseTriangularNumber = cur_n,
		first_remainder = cur_r_start,
	}
	append(&connected_strings, connection)

	return connected_strings
}
