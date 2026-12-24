import sys

mapping = {
    "A": "ROCK",
    "B": "PAPER",
    "C": "SCISSORS",
    "X": "LOSE",
    "Y": "DRAW",
    "Z": "WIN",
}
shapeScore = {"ROCK": 1, "PAPER": 2, "SCISSORS": 3}


def getInput(file):
    input = []
    with open(file, "r") as f:
        lines = [line.strip() for line in f.readlines()]
        for line in lines:
            data = line.split(" ")
            opponentChoice = mapping[data[0]]
            outcome = mapping[data[1]]
            input.append((opponentChoice, outcome))

    return input


def getShapeForOutcome(opponentChoice, outcome):
    if outcome == "DRAW":
        return opponentChoice
    elif outcome == "WIN":
        if opponentChoice == "ROCK":
            return "PAPER"
        elif opponentChoice == "PAPER":
            return "SCISSORS"
        else:
            return "ROCK"
    elif outcome == "LOSE":
        if opponentChoice == "ROCK":
            return "SCISSORS"
        elif opponentChoice == "PAPER":
            return "ROCK"
        else:
            return "PAPER"


def getScore(opponentChoice, yourChoice, outcome):
    score = 0
    score += shapeScore[yourChoice]
    if outcome == "WIN":
        score += 6
    elif outcome == "DRAW":
        score += 3

    return score


def main(file):
    print(f"Starting run for {file}")
    input = getInput(file)
    for opponentChoice, outcome in input:
        print(opponentChoice, outcome)

    answer = 0
    for opponentChoice, outcome in input:
        yourChoice = getShapeForOutcome(opponentChoice, outcome)
        answer += getScore(opponentChoice, yourChoice, outcome)

    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
