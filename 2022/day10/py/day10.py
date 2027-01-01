import sys
from collections import defaultdict


def getInput(file):
    with open(file, "r") as f:
        data = [line.strip() for line in f.readlines()]
    return data

def add_instruction_and_get_cycle_delay(timeline, current_cycle, instruction):
    match instruction[0]:
        case 'noop':
            cycles_before_execution = 1
        case 'addx':
            cycles_before_execution = 2
    timeline[current_cycle+cycles_before_execution].append(instruction)
    return cycles_before_execution

def apply_instructions_and_get_register_change(instructions):
    change = 0
    for instruction in instructions:
        match instruction[0]:
            case 'addx':
                change += int(instruction[1])
    return change

def get_signal_strength(current_cycle, register_x_value):
    return current_cycle * register_x_value

def is_sprite_visible_on_pixel(sprite_position, cycle):
    '''
    0,0 = sprite_position - 1*row - 1*column
    0,1 = sprite_position - 1*row
    0,2 = sprite_position - 1*row + 1*column

    1,0 = sprite_position - 1*column
    1,1 = sprite_position
    1,2 = sprite_position + 1*column

    2,0 = sprite_position + 1*row - 1*column
    2,1 = sprite_position + 1*row
    2,2 = sprite_position + 1*row + 1*column
    '''

    # row = 40
    column = 1
    # if cycle == 43:
    #     print(sprite_position)
    #     print(row)
    #     print(column)
    #     print(sprite_position + 1*row - 1*column)
    #     print(row)
    #     print(column)
    
    # middle row
    if cycle >= (sprite_position - 1*column) and cycle <= (sprite_position + 1*column):
        return True

    # # top row
    # elif cycle >= (sprite_position - 1*row - 1*column) and cycle <= (sprite_position - 1*row + 1*column):
    #     return True
    #
    # # bottom row
    # elif cycle >= (sprite_position + 1*row - 1*column) and cycle <= (sprite_position + 1*row + 1*column):
    #     return True

    else:
        return False
    



def main(file):
    print(f"Starting run for {file}")
    input = getInput(file)
    print(input)

    timeline = defaultdict(list)
    current_cycle = -1 # cycle starts at 0
    sprite_position = 1

    for instruction in input:
        cycles_delay = add_instruction_and_get_cycle_delay(timeline, current_cycle, instruction.split(' '))
        current_cycle += cycles_delay

        

    # next_breakpoint = 20
    # breakpoint_values =[]
    # for cycle, instructions in timeline.items():
    #     if cycle >= next_breakpoint:
    #         breakpoint_values.append(get_signal_strength(next_breakpoint, sprite_position))
    #         next_breakpoint += 40
    #     sprite_position += apply_instructions_and_get_register_change(instructions)


    grid = [['' for _ in range(40)] for _ in range(6)]
    for cycle in range(240):
        print()
        print(f'Start of Cycle: {cycle+1} [{cycle//40},{cycle%40}]')
        print(f'sprite_position: {sprite_position}')
        print(f'instructions pending end of cycle: {timeline[cycle]}')

        row = cycle // 40
        col = cycle % 40
        if is_sprite_visible_on_pixel(sprite_position+row*40, cycle):
            grid[row][col] = '#'
        else:
            grid[row][col] = '.'

        for c in range(len(grid[row])):
            print(grid[row][c], end='')
        print('\n', end='')
        sprite_position += apply_instructions_and_get_register_change(timeline[cycle])


    print('\n\n\n')
    for row in range(len(grid)):
        for col in range(len(grid[row])):
            print(grid[row][col], end='')
        print('\n', end='')
    print('\n\n\n')

    answer = 0
    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)

