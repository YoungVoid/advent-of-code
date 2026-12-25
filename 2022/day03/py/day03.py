from dataclasses import dataclass
import sys

@dataclass
class linetype:
    part1: str
    part2: str

def getInput(file):
    input = []
    with open(file, "r") as f:
        data = [line.strip() for line in f.readlines()]

    return data

def getPriority(char):
    val = ord(char)
    if val >= ord('a') and val <= ord('z'):
        return val - ord('a') + 1
    elif val >= ord('A') and val <= ord('Z'):
        return val - ord('A') + 1 + 26

def main(file):
    print(f"Starting run for {file}")
    input = getInput(file)

    answer = 0

    cursor = 0
    while cursor <= len(input) - 3:
        found = False
        line1 = input[cursor]
        line2 = input[cursor+1]
        line3 = input[cursor+2]
        for i in range(len(line1)):
            for j in range(len(line2)):
                if line1[i] == line2[j]:
                    char = line1[i]
                    if char in line3:
                        found = True
                        break
            if found:
                break
        cursor += 3


        value = getPriority(char)
        print(f'{line1=}   {line2=}   {value=}')
        answer += value



    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
