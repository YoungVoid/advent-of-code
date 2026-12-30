import sys

'''
Doing a bit of extra work on the Position + Grids just to play around. 
Could be reused for another grid-based AoC challenge later on
'''
class Position:
    def __init__(self, x, y):
        self.x = x
        self.y = y

class Grid2D:
    def __init__(self, grid):
        self.grid = grid
        self.rowcount = len(self.grid)
        self.colcount = len(self.grid[0])
        self.size = tuple((self.rowcount, self.colcount))
        self.position = Position(0,0)

    def get_value(self, position=None):
        if position is None:
            position = self.position
        return self.grid[position.x][position.y]

    def move_to(self, row, col):
        self.position.x = row
        self.position.y = col
        return self.position

    def move_up(self, count=1):
        self.position.y += count
        return self.position
    def move_down(self, count=1):
        self.position.y -= count
        return self.position
    def move_left(self, count=1):
        self.position.y += count
        return self.position
    def move_right(self, count=1):
        self.position.y -= count
        return self.position

    def move_diagonal_up_left(self, count=1):
        self.position.x -= count
        self.position.y += count
        return self.position
    def move_diagonal_up_right(self, count=1):
        self.position.x += count
        self.position.y += count
        return self.position
    def move_diagonal_down_left(self, count=1):
        self.position.x -= count
        self.position.y -= count
        return self.position
    def move_diagonal_down_right(self, count=1):
        self.position.x += count
        self.position.y -= count
        return self.position

    def get_up(self, count=1):
        return Position(self.position.x + count, self.position.y)
    def get_down(self, count=1):
        return Position(self.position.x - count, self.position.y)
    def get_left(self, count=1):
        return Position(self.position.x, self.position.y - count)
    def get_right(self, count=1):
        return Position(self.position.x, self.position.y + count)

    def get_diagonal_up_left(self, count=1):
        return Position(self.position.x + count, self.position.y - count)
    def get_diagonal_up_right(self, count=1):
        return Position(self.position.x + count, self.position.y + count)
    def get_diagonal_down_left(self, count=1):
        return Position(self.position.x - count, self.position.y - count)
    def get_diagonal_down_right(self, count=1):
        return Position(self.position.x - count, self.position.y + count)

    def distance_from_left_edge(self, position=None):
        if position is None:
            position = self.position
        return position.y
    def distance_from_right_edge(self, position=None):
        if position is None:
            position = self.position
        return self.colcount-1 - position.y
    def distance_from_top_edge(self, position=None):
        if position is None:
            position = self.position
        return self.rowcount-1 - position.x
    def distance_from_bottom_edge(self, position=None):
        if position is None:
            position = self.position
        return position.x

    def is_on_edge(self, position=None):
        if position is None:
            position = self.position
        if self.distance_from_bottom_edge(position) == 0:
            return True
        elif self.distance_from_top_edge(position) == 0:
            return True
        elif self.distance_from_left_edge(position) == 0:
            return True
        elif self.distance_from_right_edge(position) == 0:
            return True
        else:
            return False


def getInput(file):
    with open(file, "r") as f:
        data = [[int(digit) for digit in line.strip()] for line in f.readlines()]
    return data

def can_see_tree(grid):
    if grid.is_on_edge():
        print(f'can_see_tree: Is on Edge')
        return True
    else:
        # North
        is_visible = True
        for d in range(1, grid.distance_from_top_edge()+1):
            check_position = grid.get_up(d)
            print(f'can_see_tree: checking [{check_position.x},{check_position.y}]')
            print(f'can_see_tree: value {grid.get_value(check_position)} vs {grid.get_value()}')
            if grid.get_value(check_position) >= grid.get_value():
                print(f'North not visible')
                is_visible = False
                break
        if is_visible:
            print(f'North visible')
            return True

        # East
        is_visible = True
        for d in range(1, grid.distance_from_right_edge()+1):
            check_position = grid.get_right(d)
            print(f'can_see_tree: checking [{check_position.x},{check_position.y}]')
            print(f'can_see_tree: value {grid.get_value(check_position)} vs {grid.get_value()}')
            if grid.get_value(check_position) >= grid.get_value():
                print(f'East not visible')
                is_visible = False
                break
        if is_visible:
            print(f'East visible')
            return True

        # South
        is_visible = True
        for d in range(1, grid.distance_from_bottom_edge()+1):
            check_position = grid.get_down(d)
            print(f'can_see_tree: checking [{check_position.x},{check_position.y}]')
            print(f'can_see_tree: value {grid.get_value(check_position)} vs {grid.get_value()}')
            if grid.get_value(check_position) >= grid.get_value():
                print(f'South not visible')
                is_visible = False
                break
        if is_visible:
            print(f'South visible')
            return True

        # West
        is_visible = True
        for d in range(1, grid.distance_from_left_edge()+1):
            check_position = grid.get_left(d)
            print(f'can_see_tree: checking [{check_position.x},{check_position.y}]')
            print(f'can_see_tree: value {grid.get_value(check_position)} vs {grid.get_value()}')
            if grid.get_value(check_position) >= grid.get_value():
                print(f'West not visible')
                is_visible = False
                break
        if is_visible:
            print(f'West visible')
            return True

        return False


def main(file):
    print(f"Starting run for {file}")
    grid = Grid2D(getInput(file))
    i = grid.rowcount - 1
    while i >= 0 and i < grid.rowcount:
        print(i, grid.grid[i])
        i -= 1
        

    # grid.move_to(1,1)
    # print(f'{can_see_tree(grid)=}')
    # print(f'current: {grid.position.x},{grid.position.y} ({grid.get_value()})')
    # print(f'Up: {grid.get_up(1).x},{grid.get_up(1).y} ({grid.get_value(grid.get_up(1))})')
    # print(f'down: {grid.get_down(1).x},{grid.get_down(1).y} ({grid.get_value(grid.get_down(1))})')
    # print(f'left: {grid.get_left(1).x},{grid.get_left(1).y} ({grid.get_value(grid.get_left(1))})')
    # print(f'right: {grid.get_right(1).x},{grid.get_right(1).y} ({grid.get_value(grid.get_right(1))})')
    # print(f'distance from top: {grid.distance_from_top_edge()}')
    # print(f'distance from bottom: {grid.distance_from_bottom_edge()}')
    # print(f'distance from left: {grid.distance_from_left_edge()}')
    # print(f'distance from right: {grid.distance_from_right_edge()}')


    answer = 0

    for row in range(grid.rowcount):
        for col in range(grid.colcount):
            grid.move_to(row, col)
            visible = can_see_tree(grid)
            print(f'[{grid.position.x},{grid.position.y}] - {visible}')

            if visible:
                answer += 1

    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
