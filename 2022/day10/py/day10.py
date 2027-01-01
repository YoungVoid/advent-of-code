import sys
from collections import defaultdict


def getInput(file):
    with open(file, "r") as f:
        data = [line.strip() for line in f.readlines()]
    return data

def add_instruction_and_get_cycle_delay(timeline, current_cycle, instruction):
    match instruction[0]:
        case 'noop':
            # print("Found a noop: ", instruction)
            cycles_before_execution = 1
        case 'addx':
            # print("Found an addx: ", instruction)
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


def main(file):
    print(f"Starting run for {file}")
    input = getInput(file)
    print(input)

    timeline = defaultdict(list)
    current_cycle = 0
    register_x = 1

    for instruction in input:
        cycles_delay = add_instruction_and_get_cycle_delay(timeline, current_cycle, instruction.split(' '))
        current_cycle += cycles_delay

        

    next_breakpoint = 20
    breakpoint_values = []
    for cycle, instructions in timeline.items():
        print(f'{cycle}: {instructions[:]}')
        if cycle >= next_breakpoint:
            print(f"Cycle {cycle}: x({register_x})")
            breakpoint_values.append(get_signal_strength(next_breakpoint, register_x))
            next_breakpoint += 40
        register_x += apply_instructions_and_get_register_change(instructions)

    # print(f"timeline: {timeline}")

    answer = 0
    for value in breakpoint_values:
        answer += value
    print(f"Answer: {answer}")
    print(f'{0 % 40}')


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
