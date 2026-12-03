package day03

import "core:math"
import "core:fmt"
import "core:os"
import "core:time"
import "core:bytes"

TREE :: '#'
Point :: [2]f32
Square :: [4]Point
Line :: [2]Point

main :: proc() {
	start_time := time.tick_now()

	inputfile: string
	if len(os.args) == 1 {
		inputfile = fmt.aprintf("%s.%s", os.args[0], "txt")
	} else if len(os.args) >= 2 {
		inputfile = os.args[1]
	}

	grid := getInput(inputfile)

	tree_locations : [dynamic]Point
	for row in 0..<len(grid) {
		row_length := len(grid[0])
		for col in 0..<len(grid[row]) {
			if grid[row][col] == TREE {
				append(&tree_locations, Point{f32(row), f32(col)})
			}
		}
	}


	answer: int = 0
	side_length: f32
	squares_found :[dynamic]Square
	square: Square

	for tree1, i in tree_locations {
		for tree2, j in tree_locations {
			if i == j do continue
			side_length = getSideLength(tree1, tree2)
			for tree3, k in tree_locations {
				if k == i || k == j do continue
				if getSideLength(tree2, tree3) != side_length do continue
				for tree4, l in tree_locations {
					if l == i || l == j || l == k do continue
					if getSideLength(tree3, tree4) != side_length do continue
					if getSideLength(tree4, tree1) != side_length do continue
					if !isRightAngle(Line{tree1, tree2}, Line{tree2, tree3}) do continue
					square = SortPointsAndCreateSquare([4]Point{tree1, tree2, tree3, tree4})
					
					square_already_found := false
					for s in squares_found {
						if s == square {
							square_already_found = true
						}
					}
					if !square_already_found {
						append(&squares_found, square)
						answer += 1
					}
				}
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
			if len(grid) > row + square_size {
				if grid[row+square_size][col] == TREE && grid[row+square_size][i] == TREE {
					square_count += 1
				}
			}
		}
	}
	return square_count
}

getSideLength :: proc(p1, p2: Point) -> f32 {
	length := math.sqrt(math.pow(p2.x-p1.x, 2) + math.pow(p2.y-p1.y,2))
	return length
}

SortPointsAndCreateSquare :: proc(points: [4]Point) -> Square {
	sorted := points

	// bubble sort x then y. Possible to do in one probably, but I'm lazy at this point, been a long day...
	for i in 0..<len(sorted)-1 {
		for j in 0..<len(sorted)-i-1 {
			if sorted[j].x > sorted[j+1].x {
				sorted[j+1], sorted[j] = sorted[j], sorted[j+1]
			}
		}
	}
	
	for i in 0..<len(sorted)-1 {
		for j in 0..<len(sorted)-i-1 {
			if sorted[j].x == sorted[j+1].x && sorted[j].y > sorted[j+1].y {
				sorted[j+1], sorted[j] = sorted[j], sorted[j+1]
			}
		}
	}

	return Square{sorted[0], sorted[1], sorted[2], sorted[3]}
}

isRightAngle :: proc(line1, line2: Line) -> bool {
	a := Point{line1[1].x - line1[0].x, line1[1].y - line1[0].y} 
	b := Point{line2[1].x - line2[0].x, line2[1].y - line2[0].y} 
	if (a.x * b.x + a.y * b.y) == 0 {
		return true
	} else {
		return false
	}
}
