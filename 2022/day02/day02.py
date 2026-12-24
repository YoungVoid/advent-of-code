import sys

mapping = {
    "A": "ROCK",
    "B": "PAPER",
    "C": "SCISSORS",
    "X": "ROCK",
    "Y": "PAPER",
    "Z": "SCISSORS",
}
shapeScore = {"ROCK": 1, "PAPER": 2, "SCISSORS": 3}


def getInput(file):
    input = []
    with open(file, "r") as f:
        lines = [line.strip() for line in f.readlines()]
        for line in lines:
            data = line.split(" ")
            opponentChoice = mapping[data[0]]
            yourChoice = mapping[data[1]]
            input.append((opponentChoice, yourChoice))

    return input


def getOutcome(opponentChoice, yourChoice):
    if opponentChoice == yourChoice:
        return "DRAW"
    elif opponentChoice == "ROCK":
        if yourChoice == "PAPER":
            return "WIN"
        else:
            return "LOST"
    elif opponentChoice == "PAPER":
        if yourChoice == "SCISSORS":
            return "WIN"
        else:
            return "LOST"
    elif opponentChoice == "SCISSORS":
        if yourChoice == "ROCK":
            return "WIN"
        else:
            return "LOST"


def getScore(opponentChoice, yourChoice):
    score = 0
    score += shapeScore[yourChoice]
    outcome = getOutcome(opponentChoice, yourChoice)
    if outcome == "WIN":
        score += 6
    elif outcome == "DRAW":
        score += 3

    return score


def main(file):
    print(f"Starting run for {file}")
    input = getInput(file)
    for opponentChoice, yourChoice in input:
        print(opponentChoice, yourChoice)

    answer = 0
    for opponentChoice, yourChoice in input:
        answer += getScore(opponentChoice, yourChoice)

    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
