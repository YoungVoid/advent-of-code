package day08

import "core:strconv"
import "core:strings"
import "core:math"
import "core:bytes"
import "core:fmt"
import "core:os"
import "core:time"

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
		} else if parts[0] == "Password length" {
			length, _ = strconv.parse_int(parts[1], 10)
			end = start + length
		}
	}

	fmt.println("Seed -> ", seed)
	fmt.println("Start -> ", start)
	fmt.println("End -> ", end)
	answer = getString2(seed, start, end)

	// if true {
		
		// val := getString2("abcde", 1, 2)
		// fmt.println("Expected: b\nGot     :", val)

		// val := getString2("abcde", 12, 16)
		// fmt.println("Expected: caed\nGot     :", val)

		// val := getString2("abcde", 11, 16)
		// fmt.println("Expected: ccaed\nGot     :", val)

		// example 60 8
		// val := getString2("abcde", 60, 68)
		// fmt.println("Expected: dceacbed\nGot     :", val)
		// return 0
	// }

	// seed := "abcde"
	// pwdlen := 4
	// pwdstart := 11 //6 + getTriangularNumber(pwdlen-1)
	// fmt.printfln("Look for raw Start (%d) Length (%d)", pwdstart, pwdlen)
	// pwdstart -= 1
	// fmt.printfln("Look for converted Start (%d) Length (%d)", pwdstart, pwdlen)
	//
	// for i in 1..=pwdlen {
	// 	fmt.printfln("\n===\nCheck: Seed(%s) Start(%d) Length(%d)", seed, pwdstart, i)
	// 	fmt.println("Result: ", getString(seed, pwdstart, i))
	// }
	// fmt.println("\n===\n")

	// fmt.println("Result: ", getString(seed, pwdstart-1, 1))
	// fmt.println("Result: ", getString(seed, pwdstart-1, pwdlen))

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
getInverseTriangularNumber :: proc(x: f32) -> (n: int, remainder: int){
	n = int(math.ceil((-1 + math.sqrt(1+8*x))/2))
	remainder = int(x) - getTriangularNumber(n)
	return n, remainder
}

// TODO: Split into 2+ parts: need to walk through from start to length and check what steps are needed. Example start(60) length(11) has 2 steps: 60 is part of step 10 and 61-67 is part of step 11. Scared that there might be more, but could build for 2 for now
getString :: proc(seed: string, start, length: int) -> string {
	fmt.printfln("[Start Proc] Start (%d) Length (%d)", start, length)
	if length == 0 do return ""
	if start + length <= len(seed) {
		// fmt.println("Found: ", seed[start:start+length])
		// fmt.println("reverse: ", strings.reverse(seed[start:start+length]))
		// fmt.printfln("Start (%d) Length (%d)", start, length)
		fmt.printfln("[ROOT] Start (%d) Length (%d) Value (%s) Reverse (%s)", start, length, seed[start:start+length], strings.reverse(seed[start:start+length]))
		fmt.println("Returning: ", strings.reverse(seed[start:start+length]))
		return strings.reverse(seed[start:start+length])
	}

	valStart, valEnd, useVal : string
	n_start, r_start, n_end, r_end : int
	if start+1 <= len(seed) {
		fmt.println("Split Section over Seed")
		valStart = seed[start:]
		valEnd = getString(seed, 0, length-(len(seed)-start+1))
		useVal, _ = strings.join([]string{valStart, valEnd}, "")
		fmt.println("Returning: ", useVal)
		return strings.reverse(useVal)
	}

	n_start, r_start = getInverseTriangularNumber(f32(start+1 - len(seed))) // +1 since tri not start at 0
	n_end, r_end = getInverseTriangularNumber(f32(start+1 + length-1 - len(seed))) 
	fmt.printfln("Require from steps %d:%d to %d:%d", n_start,r_start,n_end,r_end)

	n, r := getInverseTriangularNumber(f32(start + length - len(seed)))
	fmt.printfln("Start (%d) Length (%d) Require Step (%d:%d)", start, length, n,r)


	val := getString(seed, n_start-1, n_start+r_start)
	if n_start == n_end { // if start to end is same step/section
		fmt.println("Same Section")
		valStart, _ = strings.join([]string{valStart, val[len(val)-1+r_start:len(val)-1+r_end+1]}, "") // r_start is negative...
		useVal = valStart
	} else {
		fmt.println("diff Section", n_start, r_start, n_end, r_end)
		valStart = val[len(val)-1+r_start:] // r_start is negative...
		fmt.println("ValStart: ",valStart)

		// Get next section
		val = getString(seed, n_end-1+n_end-1-(n_end+r_end), n_end+r_end) // 2*n_end-1+n_end+r_end is working from last char to first needed char
		fmt.println("Got Val: ", val, n_end, r_end)
		valEnd = val[:len(val)-(n_end-1+r_end)] // r_start is negative...
		useVal, _ = strings.join([]string{valEnd, valStart}, "") // reversed...
	}

	// fmt.println("Recursive Found: ", seed, val)
	fmt.printfln("[STEP] Start (%d) Length (%d) Require Step (%d:%d) Return Value (%s) Use Value (%s) (%s:%s)", start, length, n,r, val, useVal, valStart, valEnd)
	if r < 0 {
		ok: bool
		val, ok = strings.substring_from(strings.reverse(val), min(len(val)-1, abs(r)))
		if !ok {
			panic("Could not substring!")
		}
	}
	fmt.println("Returning: ", useVal)
	return useVal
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
getString2 :: proc(seed: string, start: int, end: int) -> string {
	if start == end do return ""
	depth +=1
	defer depth -=1
	printDepth()
	fmt.printfln("[GET] getString2(\"%s\", %d, %d)", seed, start, end)

	val: string
	if start <= len(seed) {
		assert(start >= 0, "Start not >= 0")
		val = seed[start-1:min(end-1, len(seed))]
		if end > len(seed) {
			valEnd := getString2(seed, len(seed)+1, end)
			val, _ = strings.concatenate([]string{val, valEnd})
		}
		printDepth()
		fmt.println("Returning early: ", val)
		return val
		// return "*"
	}
	// TODO: if start -> end over the seed boundary
	

	steps := getConnectedStrings(seed, start, end)
	defer delete_dynamic_array(steps)

	for step, i in steps {
		retrievedVal := strings.reverse(getString2(seed, step.inverseTriangularNumber, 2*step.inverseTriangularNumber))

		startPos := len(retrievedVal) - (step.end - step.start)
		if i == 0 { // only on first iter...
			// assert(startPos >= 0 && len(steps) > 1, "Start Pos is not supposed to be negative, only last in iteration should be possibly negative")
			startPos = step.inverseTriangularNumber-1 - abs(step.first_remainder)
		} else {
			startPos = 0
		}
		// if startPos < 0 do startPos = 0
		printDepth()
		fmt.println("conc: ", len(retrievedVal),step.end, step.start, startPos)
		// val, _ = strings.concatenate([]string{retrievedVal[startPos:], val})
		val, _ = strings.concatenate([]string{val,retrievedVal[startPos:startPos+(step.end-step.start)]})
		printDepth()
		fmt.printfln("<%d> Start-End [%d:%d] InverseTriangularNumber (%d:%d) Retrieved (%s) Value (%s)", i, step.start, step.end, step.inverseTriangularNumber, step.first_remainder, retrievedVal, retrievedVal[startPos:])

		// if step.end - step.start == step.inverseTriangularNumber {
		// 	val, _ = strings.concatenate([]string{val, retrievedVal})
		// }
	}




	printDepth()
	fmt.println("Returning late:", val)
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
		n, r = getInverseTriangularNumber(f32(i - len(seed))) // +1 since tri not start at 0
		fmt.println("[STEP] ", i, len(seed), n, r)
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
