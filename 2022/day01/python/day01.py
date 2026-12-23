import sys


def getInput(file):
    with open(file, "r") as f:
        data = [line.strip() for line in f.readlines()]

    return data


def main(file):
    print(f"Starting run for {file}")
    input = getInput(file)
    print(input)
    list_of_totals = []
    total = 0
    for item in input:
        if item == "":
            list_of_totals.append(total)
            total = 0
            continue

        total += int(item)
    list_of_totals.append(total)

    print(list_of_totals)
    sorted_list_of_totals = sorted(list_of_totals, reverse=True)
    print(sorted_list_of_totals)
    answer = sum(sorted_list_of_totals[0:3])
    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
