from dataclasses import dataclass
import sys

@dataclass
class range:
    low: int
    high: int

def getInput(file):
    input = []
    with open(file, "r") as f:
        data = [line.strip().split(',') for line in f.readlines()]

    return data

def isBetween(val, range):
    if val >= range.low and val <= range.high:
        return True
    else:
        return False

def isOneContained(range1, range2):
    if isBetween(range1.low, range2):
        return True
    elif isBetween(range1.high, range2):
        return True
    elif isBetween(range2.low, range1):
        return True
    elif isBetween(range2.high, range1):
        return True
    else:
        return False

def main(file):
    print(f"Starting run for {file}")
    input = getInput(file)
    for pair in input:
        print(f'{pair[0]} {pair[1]}')

    answer = 0
    for pair in input:
        low, high = pair[0].split('-')
        range1 = range(int(low), int(high))
        low, high = pair[1].split('-')
        range2 = range(int(low), int(high))

        if isOneContained(range1, range2):
            answer += 1
        

    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
