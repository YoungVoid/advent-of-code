package day01

import "core:strconv"
import "core:fmt"
import "core:os"
import "core:time"
import "core:strings"

main :: proc() {
	start_time := time.tick_now()

	inputfile: string
	if len(os.args) == 1 {
		inputfile = fmt.aprintf("%s.%s", os.args[0], "txt")
	} else if len(os.args) >= 2 {
		inputfile = os.args[1]
	}

	input := getInput(inputfile)

	// Do Stuff
	answer: int = 0

	split := strings.split_lines(string(input))
	max := [3]int{0,0,0}
	current := 0

	for line, i in split {
		if line == "" {
			replaceLowest(&max, current)
			current = 0
			continue
		}
		val, ok := strconv.parse_int(line)
		if !ok {
			panic("Could not parse int")
		}
		current += val
		if i == len(split)-1 do replaceLowest(&max, current)
	}


	for val in max {
		answer += val
	}

	fmt.printfln("Answer: %d", answer)

	elapsed := time.tick_since(start_time)
	fmt.println("Runtime (s): ", elapsed)
}

replaceLowest :: proc(arr: ^[3]int, val: int) {
	lowest_i: int = -1
	lowest_val: int = val
	for el, i in arr {
		if el < val && el < lowest_val{
			lowest_i = i
			lowest_val = el
		}
	}

	if lowest_i != -1 do arr[lowest_i] = val
}

getInput :: proc(filename: string) -> []byte {
	buffer: []byte
	err: os.Error
	buffer, err = os.read_entire_file(filename, context.allocator)
	if err != nil {
		return []byte{}
	}
	return buffer
}
