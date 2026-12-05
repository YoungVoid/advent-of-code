package day05

import "core:strconv"
import "core:math"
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
	fmt.println(string(input))

	// Do Stuff

	return answer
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

append_number :: proc(current, value: int) -> (result: int) {
	if current == 0 {
		return value
	} else {
		return current * 10 + value
	}
}

multiply_number :: proc(current, value: int) -> (result: int) {
	return current * value
}
divide_number :: proc(current, value: int) -> (result: int) {
	return current / value
}
replace_number :: proc(current, search, replace: int) -> (result: int) {

	assert(search >= 0 && search<10, "search is not 1 digit long!")
	assert(replace >= 0 && replace<10, "search is not 1 digit long!")

	current_buffer : [1024]byte
	search_buffer  : [1024]byte
	replace_buffer : [1024]byte
	strconv.write_int(current_buffer[:], i64(current), 10)
	strconv.write_int(search_buffer[:], i64(search), 10)
	strconv.write_int(replace_buffer[:], i64(replace), 10)

	for char, i in current_buffer {
		if char == search_buffer[0] {
			current_buffer[i] = replace_buffer[0]
		}
	}
	result, _ = strconv.parse_int(string(current_buffer[:]))
	return result
}

convert_to_octal_number :: proc(current: int) -> (result: int) {
	leftover := current
	digit := 1
	for {
		if leftover == 0 do break
		result += digit * (leftover % 8)
		digit *= 10
		leftover = int(math.floor(f32(leftover)/8))
	}
	return result
}
backspace_number :: proc(current: int) -> (result: int) {
	return int(math.floor(f32(current)/10))
}
