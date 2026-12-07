package day07

import "core:strconv"
import "core:bytes"
import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

Known :: struct {
	name: string,
	coordinates: [2]int,
}
Between :: struct {
	name: string,
	location1: string,
	location2: string,
}
From :: struct {
	name: string,
	offset: [2]int,
	location: string,
}

MyStruct :: union {
	Known, Between, From 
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

getAnswer :: proc(inputfile: string) -> (answer: [2]int) {
	input := getInput(inputfile)
	fmt.println(input)
	fmt.println(string(input))

	dict := make(map[string]MyStruct)

	for line in bytes.split(input, []byte{'\n'}) {
		line_str := string(line)
		parts := strings.split(line_str, " ")
		if parts[2] == "at" {
			name := parts[0]
			location: [2]int
			coordparts := strings.split(parts[3], ",")
			val, ok := strconv.parse_int(coordparts[0], 10)
			if !ok {
				fmt.eprintfln("Couldn't parse %s", coordparts[0])
			}
			location[0] = val
			val, ok = strconv.parse_int(coordparts[1], 10)
			if !ok {
				fmt.eprintfln("Couldn't parse %s", coordparts[1])
			}
			location[1] = val
			dict[name] = Known{name=name, coordinates=location}
		} else if parts[2] == "between" {
			name := parts[0]
			loc1 := parts[3]
			loc2 := parts[5]
			dict[name] = Between{name=name, location1=loc1, location2=loc2}
		} else if parts[3] == "from" {
			name := parts[0]
			offset: [2]int
			loc1 := parts[4]
			coordparts := strings.split(parts[2], ",")
			val, ok := strconv.parse_int(coordparts[0], 10)
			if !ok {
				fmt.eprintfln("Couldn't parse %s", coordparts[0])
			}
			offset[0] = val
			val, ok = strconv.parse_int(coordparts[1], 10)
			if !ok {
				fmt.eprintfln("Couldn't parse %s", coordparts[1])
			}
			offset[1] = val
			dict[name] = From{name=name, offset=offset, location=loc1}
		} else {
			panic("Could not determine type")
		}

	}

	for k, v in dict {
		// switch v in dict[k] {
		// case Known: fmt.println("Known: ", k)
		// case Between: fmt.println("Between: ", k)
		// case From: fmt.println("From: ", k)
		// }
		fmt.println(k, v)
	}

	// Do Stuff
	convertToKnown(&dict, "SHOVEL")
	fmt.println(dict["SHOVEL"])

	answer = dict["SHOVEL"].(Known).coordinates

	return answer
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

convertToKnown :: proc(dict: ^map[string]MyStruct, key: string) {
	switch k in dict[key] {
	case Known: return
	case Between: {
		fmt.printfln("Converting (Between).%s to (Known).%s", key, key)
		betweenLoc1 := dict[key].(Between).location1
		betweenLoc2 := dict[key].(Between).location2
		convertToKnown(dict, betweenLoc1)
		convertToKnown(dict, betweenLoc2)
		coords := [2]int{
			(dict[betweenLoc1].(Known).coordinates.x + dict[betweenLoc2].(Known).coordinates.x)/2,
			(dict[betweenLoc1].(Known).coordinates.y + dict[betweenLoc2].(Known).coordinates.y)/2 
		}
		dict[key] = Known{name=key, coordinates=coords}
		fmt.printfln("Converted (Between).%s to (Known).%s with coordinates[%d,%d]", key, key, coords.x, coords.y)

	}
	case From: {
		fmt.printfln("Converting (From).%s to (Known).%s", key, key)
		fromLoc := dict[key].(From).location
		convertToKnown(dict, fromLoc)
		coords := [2]int{
			dict[fromLoc].(Known).coordinates.x + dict[key].(From).offset.x,
			dict[fromLoc].(Known).coordinates.y + dict[key].(From).offset.y 
		}
		dict[key] = Known{name=key, coordinates=coords}
		fmt.printfln("Converted (Between).%s to (Known).%s with coordinates[%d,%d]", key, key, coords.x, coords.y)
	}
	}
}
