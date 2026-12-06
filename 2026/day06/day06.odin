package day06

import "core:math"
import "core:strconv"
import "core:bytes"
import "core:fmt"
import "core:os"
import "core:time"

Node :: struct {
	id: int,
	edges: [4]int,
}

VERBOSE :: false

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
	if (VERBOSE) do fmt.println(input)
	if (VERBOSE) do fmt.println(string(input))

	nodes: [dynamic]Node
	defer delete_dynamic_array(nodes)
	maxNode := 0
	for line, abc in bytes.split(input, []byte{'\n'}) {
		if (VERBOSE) do fmt.printfln("line(%d): %s", abc, string(line))
		nodeParts := bytes.split(line, []byte{'-'}) 
		val: int
		ok: bool
		val, ok = strconv.parse_int(string(nodeParts[0]), 10)
		if (VERBOSE) do fmt.println("new node id: ", val-1)
		assert(ok, "Failed to parse node id")
		newNode := Node{ id = val-1, edges = [4]int{-1, -1, -1, -1} }
		if newNode.id + 1 > maxNode do maxNode = newNode.id + 1
		i := 0
		for edge in bytes.split(nodeParts[1], []byte{','}) {
			// if (VERBOSE) do fmt.println("edge: ", string(edge))
			val, ok = strconv.parse_int(string(edge), 10)
			assert(ok, "Failed to parse node edge")
			newNode.edges[i] = val-1

			edgeExists := false
			for node in nodes {
				if node.id == newNode.edges[i] {
					edgeExists = true
					break
				}
			}
			if !edgeExists { 
				sortAndInsertNode(&nodes, Node{
						id = newNode.edges[i], 
						edges = [4]int{-1, -1, -1, -1} 
						})
			}

			i += 1
		}
		sortAndInsertNode(&nodes, newNode)
	}
	if (VERBOSE) do fmt.printfln("Created %d Nodes, biggest %d", len(nodes), maxNode)


	AdjacencyMatrix:= make([dynamic][]int)
	defer delete_dynamic_array(AdjacencyMatrix)

	for _ in 0..<maxNode {
		row := make([]int, maxNode)
		append(&AdjacencyMatrix, row)
	}
	defer {
		for row in AdjacencyMatrix {
			delete(row)
		}
	}
	if (VERBOSE) do fmt.println("Initialized Adjacency Matrix")

	

	for node in nodes {
		for edgeId in node.edges {
			if edgeId == -1 do break
			if (VERBOSE) do fmt.printfln("link %d to %d", node.id+1, edgeId+1)
			AdjacencyMatrix[node.id][edgeId] = 1
			AdjacencyMatrix[edgeId][node.id] = 1
		}
	}
	if (VERBOSE) do fmt.println("Finalized Adjacency Matrix")
	
	/* Example Adjacency Matrix should be:

		 1 2 3 4 5 6 7 8 9
	   ┌───────────────────
	 1 │ 0 0 1 1 0 1 0 0 0
	 2 │ 0 0 0 0 1 0 0 0 1
	 3 │ 1 0 0 0 0 0 0 1 0
	 4 │ 1 0 0 0 0 0 0 0 1
	 5 │ 0 1 0 0 0 1 1 0 0
	 6 │ 1 0 0 0 1 0 0 1 1
	 7 │ 0 0 0 0 1 0 0 1 0
	 8 │ 0 0 1 0 0 1 1 0 0
	 9 │ 0 1 0 1 0 1 0 0 0
	 
	 */
	
	for node in nodes {
		if (VERBOSE) do fmt.println(node)
	}

	for row in AdjacencyMatrix {
		for val in row {
			if (VERBOSE) do fmt.printf("%d ", val)
		}
		if (VERBOSE) do fmt.print("\n")
	}

	if (VERBOSE) do fmt.println("=== Corners ===")
	startingCorner := -1
	for row, r in AdjacencyMatrix {
		edgeCount := 0
		for col, c in AdjacencyMatrix {
			if AdjacencyMatrix[r][c] > 0 do edgeCount += 1
		}
		for i in 0..<maxNode {
			if AdjacencyMatrix[i][r] > 0 do AdjacencyMatrix[i][r] = edgeCount
		}
		if edgeCount == 2 {
			if (VERBOSE) do fmt.println(r)
			startingCorner = r
		}
	}

	for row in AdjacencyMatrix {
		for val in row {
			if (VERBOSE) do fmt.printf("%d ", val)
		}
		if (VERBOSE) do fmt.print("\n")
	}
	
	// to get the middle:
	//   1. Walk from corner to corner. They may be 2 sizes, or the same size. Either way, walk at least 3. Count how many connections it is.
	//      you know you are walking corner to corner, because corner is adjacent 2, edge 3, and inside 4. Stay on 3 looking for 2. Don't backtrack...
	//   2. Once sizes found, half them. Lets say 7 long and 5 long. We don't care which we take first. From a corner, go 7/2 round up = 4, go 4 along an edge, then go 

	gsize:= [2]int{1,1}
	previousPos := -1
	currentPos := startingCorner
	if (VERBOSE) do fmt.println("Starting Corner: ", startingCorner)

	// Corner to Corner to get Width, then Corner to corner to get Height
	cornersFound := 0
	for cornersFound < 2 {
		if (VERBOSE) do fmt.println("Options: ", AdjacencyMatrix[currentPos])
		for nextNeighborCount, nextPos in AdjacencyMatrix[currentPos] {
			if nextNeighborCount == 2 && nextPos != previousPos {
				if (VERBOSE) do fmt.printfln("Corner Found: [%d][%d]", currentPos, nextPos)
				gsize[cornersFound] += 1
				cornersFound += 1
				previousPos = currentPos
				currentPos = nextPos
				break
			} else if nextNeighborCount == 3 && nextPos != previousPos {
				if (VERBOSE) do fmt.printfln("Edge Found: [%d][%d]", currentPos, nextPos)
				gsize[cornersFound] += 1
				previousPos = currentPos
				currentPos = nextPos
				break
			} else {
				// keep going...
			}
		}
	}
	fmt.printfln("Grid Size: %dx%d", gsize.x,gsize.y)

	// Walk from corner to middle, then middle towards the middle, doing 2 lanes to make sure we go to the centre

	middle := [2]int{int(math.floor(f32(gsize.x)/2)), int(math.floor(f32(gsize.y)/2))} // dont need to add 1 since we dont count the first starting point (corner and mid-edge)
	fmt.println("Middle: ", middle)

	fmt.println("Start Walk to Center of Edge")
	previousPos = -1
	currentPos = startingCorner
	steps := middle.x
	for steps > 0 {
		for nextNeighborCount, nextPos in AdjacencyMatrix[currentPos] {
			if nextNeighborCount == 3 && nextPos != previousPos {
				if (VERBOSE) do fmt.printfln("Edge Found: [%d][%d]", currentPos, nextPos)
				steps -= 1
				previousPos = currentPos
				currentPos = nextPos
				break
			}
		}
	}

	// Start Walk to Center
	fmt.println("Start Walk to Center")
	guideCurrentPos := previousPos 
	guidePreviousPos := -1
	previousPos = -1
	if (VERBOSE) do fmt.println("Currently at: ", currentPos)
	if (VERBOSE) do fmt.println("Guide at: ", guideCurrentPos)
	// got current pos
	neighbors: [dynamic]int
	guideNeighbors: [dynamic]int
	nextNeighbors: [dynamic]int
	defer {
		delete_dynamic_array(neighbors)
		delete_dynamic_array(guideNeighbors)
		delete_dynamic_array(nextNeighbors)
	}

	steps = middle.y
	foundGuidePos := false
	for steps > 0 {
		clear_dynamic_array(&neighbors)
		getNeighbors(&neighbors, &AdjacencyMatrix, currentPos)
		clear_dynamic_array(&guideNeighbors)
		getNeighbors(&guideNeighbors, &AdjacencyMatrix, guideCurrentPos)
		fmt.printfln("CurrentPos(%d), PreviousPos(%d), guideCurrentPos(%d), guidePrevPos(%d)", currentPos, previousPos, guideCurrentPos, guidePreviousPos)
		fmt.println("Neighbors", neighbors[:])
		fmt.println("Guide Neighbors", guideNeighbors[:])
		fmt.println(neighbors[:])
		for node in neighbors {
			if node == guideCurrentPos do continue
			if node == previousPos do continue
			fmt.printfln("Checking Current Pos Neighbor: %d", node)
			// if node != 4 do continue
			clear_dynamic_array(&nextNeighbors)
			getNeighbors(&nextNeighbors, &AdjacencyMatrix, node)
			fmt.println("Next Neighbors", nextNeighbors[:])
			// check if next neighbor contains guide neighbor, if so then this is the correct direction
			foundGuidePos = false
			for node2 in nextNeighbors {
				if node2 == currentPos do continue
				for guideNode in guideNeighbors {
					if guideNode == currentPos do continue
					if guideNode == guidePreviousPos do continue
					fmt.println("Guide Check: ", guideNode, node2, previousPos, guideCurrentPos)
					if guideNode == node2 {
						foundGuidePos = true
						guidePreviousPos = guideCurrentPos
						guideCurrentPos = guideNode // move guide to his next pos
						fmt.println("Found Guide: ", guideCurrentPos)
						fmt.println("Set Current to: ", node)
						break
					}
				}
				if foundGuidePos do break
			}
			if foundGuidePos { // move us to the next position
				previousPos = currentPos
				currentPos = node
				steps -= 1
				fmt.printfln("Found Next Position: %d (%d steps left)", currentPos, steps)
				break
			}
		}
		if !foundGuidePos {
			fmt.println("Did not find Guide??")
			break
		}
	}

	fmt.println("Middle: ", currentPos+1)





	




	return answer
}

getNeighbors :: proc(neighbors: ^[dynamic]int, AdjMat: ^[dynamic][]int, pos: int) {
	for nextNeighborCount, nextPos in AdjMat[pos] {
		if nextNeighborCount > 0 {
			append(neighbors, nextPos)
		}
	}
}

sortAndInsertNode :: proc(nodeArr: ^[dynamic]Node, node: Node) {
	if (VERBOSE) do fmt.println("sortAndInserting: ", node)
	cursize := len(nodeArr)
	assert(node.id != -1, "node id = -1...")
	added := false
	for i in 0..<cursize {
		// if (VERBOSE) do fmt.printfln("iter: (%d/%d)", i, len(nodeArr))
		if node.id < nodeArr[i].id {
			inject_at_elem(nodeArr, i, node) 
			added = true
			if (VERBOSE) do fmt.println("Added node: ", node)
			for node in nodeArr {
				if (VERBOSE) do fmt.println(node)
			}
			break
		}
		if node.id == nodeArr[i].id {
			for edge, j in node.edges {
				if edge == -1 do break
				emptyEdgeIdx := -1
				for e, k in nodeArr[i].edges {
					if e == edge do break // already exists
					if e == -1 {
						emptyEdgeIdx = k
						break
					}
				}
				if emptyEdgeIdx != -1 {
					assert(emptyEdgeIdx < len(nodeArr[i].edges), "emptyEdgeIdx should not be pointing outside array")
					nodeArr[i].edges[emptyEdgeIdx] = edge
				}
			}
			added = true
			break
		}
	}
	if !added do append(nodeArr, node)
	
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

parseNodes :: proc([][]byte)
