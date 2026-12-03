package day03

import "core:fmt"
import "core:os"
import "core:time"
import "core:bytes"

TREE :: '#'

main :: proc() {
	start_time := time.tick_now()

	inputfile: string
	if len(os.args) == 1 {
		inputfile = fmt.aprintf("%s.%s", os.args[0], "txt")
	} else if len(os.args) >= 2 {
		inputfile = os.args[1]
	}

	grid := getInput(inputfile)
	fmt.printfln("%q", grid)
	fmt.println(grid)


	answer: int = 0

	for row in 0..<len(grid) {
		row_length := len(grid[0])
		for col in 0..<len(grid[row]) {
			if grid[row][col] == TREE {
				answer += getSquaresFromPoint(&grid, row, col)
			}
		}
	}


	fmt.printfln("Answer: %d", answer)

	elapsed := time.tick_since(start_time)
	fmt.println("Runtime (s): ", elapsed)
}

getInput :: proc(filename: string) -> [][]byte {
	buffer: []byte
	err: os.Error
	buffer, err = os.read_entire_file(filename, context.allocator)
	if err != nil {
		return [][]byte{}
	}
	if buffer[len(buffer)-1] == '\n' do buffer = buffer[:len(buffer)-1]
	grid := bytes.split(buffer, []byte{'\n'})
	return grid
}

getSquaresFromPoint :: proc(grid: ^[][]byte, row: int, col: int) -> (square_count: int) {
	square_count = 0
	square_size: int
	for i in col+1..<len(grid[row]) {
		if grid[row][i] == TREE {
			square_size = i - col
			fmt.printfln("Row(%d) Col(%d) squaresize(%d), len(%d)", row, col, square_size, len(grid))
			if len(grid) > row + square_size {
				if grid[row+square_size][col] == TREE && grid[row+square_size][i] == TREE {
					square_count += 1
				}
			}
		}
	}
	return square_count
}
