package day02

import "core:fmt"
import "core:os"
import "core:time"

moves :: enum byte {
	red    = 'r',
	orange = 'o',
	yellow = 'y' ,
	green  = 'g',
	blue   = 'b',
	violet = 'v',
}

main :: proc() {
	start_time := time.tick_now()

	inputfile: string
	if len(os.args) == 1 {
		inputfile = fmt.aprintf("%s.%s", os.args[0], "txt")
	} else if len(os.args) >= 2 {
		inputfile = os.args[1]
	}

	input := getInput(inputfile)
	fmt.println("Input: ", input)




	current_pos := 0
	answer: int = 0

	distance: int
	for i in 0..<len(input) {
		distance = input[i] - current_pos
		if distance <= 0 do distance = 6 + distance
		current_pos = input[i]
		answer += distance
	}


	fmt.printfln("Answer: %d", answer)

	elapsed := time.tick_since(start_time)
	fmt.println("Runtime (s): ", elapsed)
}

getInput :: proc(filename: string) -> [dynamic]int {
	buffer: []byte
	err: os.Error
	buffer, err = os.read_entire_file(filename, context.allocator)
	if err != nil {
		return [dynamic]int{}
	}
	fmt.println("Input: ", string(buffer))
	input: [dynamic]int
	input = make([dynamic]int, len(buffer)-1, len(buffer)-1)
	countArr := [len(moves)]int{}
	for i in 0..<len(buffer)-1 {
		switch moves(buffer[i]) {
		case .red: countArr[0] += 1
		case .orange: countArr[1] += 1
		case .yellow: countArr[2] += 1
		case .green: countArr[3] += 1
		case .blue: countArr[4] += 1
		case .violet: countArr[5] += 1
		}
	}
	
	biggest_distance := 0
	array_pos := 0
	for j in 0..<6 {
		biggest_distance = 6 - j
		if (biggest_distance == 6) do biggest_distance = 0
		for i in array_pos..<array_pos+countArr[biggest_distance] {
			input[i] = biggest_distance
		}
		array_pos += countArr[biggest_distance]
	}
	

	return input
}
