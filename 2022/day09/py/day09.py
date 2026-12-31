import math
import sys

class Position:
    def __init__(self, x, y):
        self.x = x
        self.y = y

    def __repr__(self):
        return f'Position({self.x},{self.y})'

    def copy(self):
        return Position(self.x, self.y)

    def apply_move(self, move):
        if move.direction == 'U':
            self.x += move.distance
        elif move.direction == 'D':
            self.x -= move.distance
        elif move.direction == 'L':
            self.y -= move.distance
        elif move.direction == 'R':
            self.y += move.distance

    def get_tuple(self):
        return self.x, self.y
    def get_vector_from(self, position):
        x = self.x - position.x
        y = self.y - position.y
        return x, y
    def get_distance_from(self, position):
        x_diff = self.x - position.x
        y_diff = self.y - position.y
        return math.sqrt(math.pow(x_diff, 2) + math.pow(y_diff, 2))

class Move:
    def __init__(self, direction, distance):
        self.direction = direction
        self.distance = int(distance)
    def __repr__(self):
        return f'{self.direction}({self.distance})'

def getInput(file):
    data = []
    with open(file, "r") as f:
        for line in f.readlines():
            direction, distance = line.strip().split()
            data.append(Move(direction, distance))
    return data


def main(file):
    print(f"Starting run for {file}")
    input = getInput(file)
    print(input)
        
    tail_positions_visited = set()
    head = Position(0,0)
    previous_head = Position(0,0)
    tail = Position(0,0)
    tail_positions_visited.add(tail.get_tuple())

    for move in input:
        for _ in range(move.distance):
            single_step = Move(move.direction, 1)
            previous_head = head.copy()
            head.apply_move(single_step)
            x_change, y_change = tail.get_vector_from(head)
            if not (x_change >= -1 and x_change <= 1 and y_change >= -1 and y_change <= 1):
                tail = previous_head.copy()
                tail_positions_visited.add(tail.get_tuple())
                print(f'{previous_head} -> {head}    |    Tail {tail} ({type(x_change)},{type(y_change)})')
            else:
                print(f'{previous_head} -> {head}')


    print(f"Tail Positions Visited: {len(tail_positions_visited)}")
    for pos in tail_positions_visited:
        print(pos)

    answer = len(tail_positions_visited)
    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
