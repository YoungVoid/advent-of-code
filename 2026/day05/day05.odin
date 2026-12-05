package day05

import "core:slice"
import "core:bytes"
import "core:strings"
import "core:strconv"
import "core:math"
import "core:fmt"
import "core:os"
import "core:time"

button_kind :: enum {
	append, 
	multiply, 
	divide, 
	replace, 
	octal, 
	backspace, 
}

Button :: struct {
	kind: button_kind,
	params: [2]int,
	strval: string,
}

Possibility :: struct {
	buttons: [3]Button,
	result: int,
}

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

// if run dirty test, then dont run next
rundirtyTest :: proc(run: bool) -> bool {
	if !run do return run

	append_btn := Button{kind = .append, params = [2]int{9, 0}, strval = "[9]"}
	mult_btn := Button{kind = .multiply, params = [2]int{9, 0}, strval = "[*9]"}
	div_btn := Button{kind = .divide, params = [2]int{2, 0}, strval = "[/2]"}
	repl_btn := Button{kind = .replace, params = [2]int{1, 9}, strval = "[1->9]"} 
	oct_btn := Button{kind = .octal, params = [2]int{0, 0}, strval = "[oct]"} 
	backspace_btn := Button{kind = .backspace, params = [2]int{0, 0}, strval = "[bksp]"}
	test := 0
	test = doButtonAndGetResult(append_btn, test)
	fmt.println("Test A: ", test)
	test = doButtonAndGetResult(repl_btn, test)
	fmt.println("Test B: ", test)

	return run
}

getAnswer :: proc(inputfile: string) -> (answer: int) {
	input := getInput(inputfile)
	fmt.println(input)
	fmt.println(string(input))

	if rundirtyTest(false) do return // if run dirty test, then dont run next
	

	operations := strings.split(string(input), " ")
	fmt.println(operations)
	buttons: [dynamic]Button
	for op in operations {
		btn := getButton(op)
		append(&buttons, btn)
	}

	fmt.println("=== Buttons ===\n", buttons)

	possibilities: [dynamic]Possibility
	append(&possibilities, Possibility{result=0}) // no buttons pressed
	sum: int
	for ix1 in 0..<len(buttons) {
		if !(buttons[ix1].kind == .append || buttons[ix1].kind == .replace) do continue // you'll only get 0 if the first button isn't an append/replace, so lets optimize this a little...
		sum = 0
		sum = doButtonAndGetResult(buttons[ix1], sum)
		addPossibilityIfUniqueResult(&possibilities, Possibility{
			result=sum,
			buttons = [3]Button{buttons[ix1], Button{}, Button{}}
		})
		for ix2 in 0..<len(buttons) {
			sum = 0
			sum = doButtonAndGetResult(buttons[ix1], sum)
			sum = doButtonAndGetResult(buttons[ix2], sum)
			addPossibilityIfUniqueResult(&possibilities, Possibility{
				result=sum,
				buttons = [3]Button{buttons[ix1], buttons[ix2], Button{}}
			})
			for ix3 in 0..<len(buttons) {
				sum = 0
				sum = doButtonAndGetResult(buttons[ix1], sum)
				sum = doButtonAndGetResult(buttons[ix2], sum)
				sum = doButtonAndGetResult(buttons[ix3], sum)
				addPossibilityIfUniqueResult(&possibilities, Possibility{
					result=sum,
					buttons = [3]Button{buttons[ix1], buttons[ix2], buttons[ix3]}
				})
			}
		}
	}
	fmt.println("=== Possibilities ===")
	printPossibilities(&possibilities, false)

	answer = 0
	for p in possibilities {
		answer += p.result
	}

	return answer
}

getButton :: proc(str: string) -> Button{
	if str == "[oct]" {
		return Button{kind=.octal, strval=str}
	}
	if str == "[bksp]" {
		return Button{kind=.backspace, strval=str}
	}

	for char,i in str {
		if char == '*' {
			val, _ := strconv.parse_int(str[i+1:len(str)-1])
			return Button{kind=.multiply, params = [2]int{val, 0}, strval=str}
		}
		if char == '/' {
			val, _ := strconv.parse_int(str[i+1:len(str)-1])
			return Button{kind=.divide, params = [2]int{val, 0}, strval=str}
		}
		if char == '>' {
			search, _ := strconv.parse_int(str[1:i-1])
			replace, _ := strconv.parse_int(str[i+1:len(str)-1])
			return Button{kind=.replace, params = [2]int{search, replace}, strval=str}
		}
	}
	val, _ := strconv.parse_int(str[1:len(str)-1])
	return Button{kind=.append, params = [2]int{val, 0}, strval=str}
}

doButtonAndGetResult :: proc(btn: Button, current_number: int) -> (result: int) {
	switch btn.kind {
	case .append: return append_number(current_number, btn.params[0])
	case .multiply: return multiply_number(current_number, btn.params[0])
	case .divide: return divide_number(current_number, btn.params[0])
	case .replace: return replace_number(current_number, btn.params[0], btn.params[1])
	case .octal: return convert_to_octal_number(current_number)
	case .backspace: return backspace_number(current_number)
	}
	return -1
}

addPossibilityIfUniqueResult :: proc(plist: ^[dynamic]Possibility, p: Possibility) {
	for pos in plist {
		if pos.result == p.result do return
	}
	append(plist, p)
}

possibility_order :: proc(lhs, rhs: Possibility) -> bool {
	return lhs.result < rhs.result
}

printPossibilities :: proc(plist: ^[dynamic]Possibility, sort: bool) {
	sorted: [dynamic]Possibility
	if sort {
		sorted = slice.clone_to_dynamic(plist^[:])
		slice.sort_by(plist^[:], possibility_order)
	} else {
		sorted = plist^
	}
	for p in plist {
		fmt.printfln("%d: %s%s%s", p.result, p.buttons[0].strval,p.buttons[1].strval,p.buttons[2].strval)
	}
}


getInput :: proc(filename: string) -> []byte {
	buffer: []byte
	err: os.Error
	buffer, err = os.read_entire_file(filename, context.allocator)
	if err != nil {
		return []byte{}
	}
	buffer = bytes.trim_right(buffer, []byte{'\n'})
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
