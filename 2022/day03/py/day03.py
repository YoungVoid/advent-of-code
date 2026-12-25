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

    for line in input:
        found = False
        part1 = line[:len(line)//2]
        part2 = line[len(line)//2:]
        for i in range(len(part1)):
            for j in range(len(part2)):
                if part1[i] == part2[j]:
                    found = True
                    char = part1[i]
                    break
            if found:
                break


        value = getPriority(char)
        print(f'{part1=}   {part2=}   {value=}')
        answer += value



    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
