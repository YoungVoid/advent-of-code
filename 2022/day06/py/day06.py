import sys


def getInput(file):
    with open(file, "r") as f:
        data = f.read().strip()
    return data


def main(file):
    print(f"Starting run for {file}")
    input = getInput(file)
    print(input)
        
    answer = 0

    cursor = 4

    for cursor in range(13, len(input)):
        marker = input[cursor-13:cursor+1] # end is exclusive
        valid = True
        for char in marker:
            if marker.count(char) > 1:
                valid = False
                break 
        if valid:
            answer = cursor + 1
            break

    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
