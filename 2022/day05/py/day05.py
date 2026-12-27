import sys

class move:
    def __init__(self, count, fromStack, toStack):
        self.count = int(count)
        self.fromStack = fromStack
        self.toStack = toStack

    def __repr__(self):
        return f'move {self.count} from {self.fromStack} to {self.toStack}'



def getInput(file):
    crates = {}
    crates_tmp = [] # add crates in a list until we get the names, then can move to dict
    names = []
    moves = []
    with open(file, "r") as f:
        data = f.readlines()

    # for line in data:
    #     print(line, sep='')

    read_state = 'CRATES'
    for i in range(0, len(data[0])//4):
        crates_tmp.append(list())

    for line in data:
        # print(f'{len(line)=}')
        stripped = line.strip()
        if stripped == '':
            read_state = 'MOVES'
            continue
        if stripped[0].isdigit():
            read_state = 'NAMES'
            names = stripped.split('   ')

        if read_state == 'CRATES':
            # print(line)
            for i in range(1, len(line), 4):
                char = line[i]
                # print(i, char)
                if char != ' ':
                    crates_tmp[i//4].insert(0, char)

        elif read_state == 'MOVES':
            split = stripped.split(' ')
            # print(split)
            count = split[1]
            fromStack = split[3]
            toStack = split[5]
            moves.append(move(count, fromStack, toStack))



    for i in range(len(names)):
        name = names[i]
        crates[name] = crates_tmp[i]




    # print(f'{data=}')
    # print(f'{crates=}')
    # print(f'{crates_tmp=}')
    # print(f'{names=}')
    # print(f'{moves=}')
    
    return crates, moves

def main(file):
    print(f"Starting run for {file}")
    crates, moves = getInput(file)
    for k, v in crates.items():
        print(f'{k}: {v}')
    for move in moves:
        print(move)
        

    for move in moves:
        moving_crates = []
        for i in range(move.count):
            crate = crates[move.fromStack].pop()
            moving_crates.insert(0, crate)
        for crate in moving_crates:
            crates[move.toStack].append(crate)
            

    answer = ''
    for k, v in crates.items():
        print(f'{k}: {v}')
        answer += v[-1]
    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
