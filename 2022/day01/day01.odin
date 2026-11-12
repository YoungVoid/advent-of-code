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
	max := 0
	current := 0
	for line in split {
		if line == "" {
			if current > max do max = current
			current = 0
			continue
		}
		val, ok := strconv.parse_int(line)
		if !ok {
			panic("Could not parse int")
		}
		current += val
	}


	answer = max

	fmt.printfln("Answer: %d", answer)

	elapsed := time.tick_since(start_time)
	fmt.println("Runtime (s): ", elapsed)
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
