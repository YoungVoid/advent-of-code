package day11

import "core:strconv"
import "core:bytes"
import "core:strings"
import "core:fmt"
import "core:os"
import "core:time"

main :: proc() {

	inputfile: string
	for inputfile in os.args[1:] {
		fmt.println("Start of File: ", inputfile)
		start_time := time.tick_now()

		answer := getAnswer(inputfile)

		fmt.printfln("Answer: %d", answer)

		elapsed := time.tick_since(start_time)
		fmt.println("Runtime (s): ", elapsed)
	}
}

getAnswer :: proc(inputfile: string) -> (answer: int) {
	input := getInput(inputfile)
	fmt.println(input)
	// fmt.println(string(input))

	acc := 2026
	for line in strings.split(input, "\n") {
		parts := strings.split(line, " ")

		/*
		     0 1   2 3  4  5   6 7   8
		 * acc = acc + 48 if acc < 460
		*/
		value: int
		ok: bool

		if len(parts) == 9 {
			value, ok = strconv.parse_int(parts[8], 10)
			if !ok do panic("Could not parse if value!")
			if parts[7] == "<" {
				if acc > value do continue
			} else {
				if acc < value do continue
			}
		}

		if parts[2] == "acc" {
			value, ok = strconv.parse_int(parts[4], 10)
			if !ok do panic("Could not parse if value!")
			fmt.printfln("Acc(%d) Value(%d)", acc, value)
			if parts[3] == "+" {
				acc += value
			} else {
				acc -= value
			}
		} else {
			value, ok = strconv.parse_int(parts[2], 10)
			if !ok do panic("Could not parse if value!")
			fmt.printfln("Acc(%d) Value(%d)", acc, value)
			if parts[3] == "-" {
				acc = -acc
			}
			acc += value
		}

		
	}

	answer = acc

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
