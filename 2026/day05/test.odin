package day05

import "core:fmt"
import "core:testing"

@(test)
test__append_number :: proc(t: ^testing.T) {
	value := 0
	value = append_number(value, 3)
	testing.expectf(t, value == 3, "0 append 3 should be 3, got %d", value)
	value = append_number(value, 3)
	testing.expectf(t, value == 33, "3 append 3 should be 33, got %d", value)

	// Test 4 display limit
	value = append_number(333, 3)
	testing.expectf(t, value == 3333, "333 append 3 should be 3333, got %d", value)
	value = append_number(3333, 3)
	testing.expectf(t, value == 3333, "3333 append 3 should be 3333, got %d", value)

}

@(test)
test__multiply_number :: proc(t: ^testing.T) {
	value := 0
	value = multiply_number(value, 11)
	testing.expectf(t, value == 0, "0 multiply 11 should be 0, got %d", value)
	value = 123
	value = multiply_number(value, 11)
	testing.expectf(t, value == 1353, "123 multiply 11 should be 1353, got %d", value)

	// Test 4 display limit
	value = multiply_number(4096, 2)
	testing.expectf(t, value == 8192, "4096 multiply 2 should be 8192, got %d", value)
	value = multiply_number(8192, 2)
	testing.expectf(t, value == 8192, "8192 multiply 2 should be 8192, got %d", value)

}

@(test)
test__divide_number :: proc(t: ^testing.T) {
	value := 118
	value = divide_number(value, 7)
	testing.expectf(t, value == 16, "118 divide 7 should be 16, got %d", value)
	value = divide_number(value, 7)
	testing.expectf(t, value == 2, "16 divide 7 should be 2, got %d", value)
}

@(test)
test__replace_number :: proc(t: ^testing.T) {
	value := 101
	value = replace_number(value, 1, 8)
	testing.expectf(t, value == 808, "101 replace 1 with 8 should be 808, got %d", value)
	value = 0
	value = replace_number(value, 0, 8)
	testing.expectf(t, value == 8, "0 replace 0 with 8 should be 8, got %d", value)
}

@(test)
test__convert_to_octal_number :: proc(t: ^testing.T) {
	value := 45
	value = convert_to_octal_number(value)
	testing.expectf(t, value == 55, "45 converted to octal should be 55, got %d", value)
	value = 123
	value = convert_to_octal_number(value)
	testing.expectf(t, value == 173, "123 converted to octal should be 173, got %d", value)
	value = convert_to_octal_number(value)
	testing.expectf(t, value == 255, "173 converted to octal should be 255, got %d", value)

	// Test 4 display limit
	value = convert_to_octal_number(9000)
	testing.expectf(t, value == 9000, "9000 converted to octal should be 9000, got %d", value)

}

@(test)
test__backspace_number :: proc(t: ^testing.T) {
	value := 23
	value = backspace_number(value)
	testing.expectf(t, value == 2, "23 backspaced should be 2, got %d", value)
	value = backspace_number(value)
	testing.expectf(t, value == 0, "2 backspaced should be 0, got %d", value)
}
