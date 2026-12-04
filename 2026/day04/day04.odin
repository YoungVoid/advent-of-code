package day04

import "core:bytes"
import "core:fmt"
import "core:os"
import "core:time"

WILDCARD :: byte('?')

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
	fmt.printfln("%s", input)

	instruction: []byte
	line := bytes.join(input, []byte{})
	instruction = reduceInstruction(line)
	fmt.printfln("%s: %s [%d]", line, instruction, len(instruction))
	answer += len(instruction)

	return answer
}

getInput :: proc(filename: string) -> [][]byte {
	buffer: []byte
	err: os.Error
	buffer, err = os.read_entire_file(filename, context.allocator)
	if err != nil {
		return [][]byte{}
	}
	return bytes.split(buffer[:len(buffer)-1], []byte{'\n'})
}

reduceInstruction :: proc(instruction: []byte) -> []byte {
	pattern: [dynamic]byte
	for i in 1..<len(instruction) {
		clear(&pattern)
		for j in 0..<i do append(&pattern, instruction[j])

		// replace wildcards if they ever match with char, if they dont then we dont care
		for j in 0..<len(pattern) {
			if pattern[j] == WILDCARD {
				pos := j
				replaceByte := WILDCARD
				for {
					pos += len(pattern)
					if pos >= len(instruction) do break
					if instruction[pos] == WILDCARD do continue
					replaceByte = instruction[pos]
					break
				}
				pattern[j] = replaceByte
			}
		}

		if isValidInstruction(instruction, pattern[:]) {
			return pattern[:]
		}
	}
	return instruction
}

isValidInstruction :: proc(line, instruction: []byte) -> bool {
	for i in 0..<len(line) {
		if !(line[i] == instruction[i%len(instruction)] || line[i] == WILDCARD) do return false
	}
	return true
}
