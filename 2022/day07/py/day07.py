import sys


def getInput(file):
    with open(file, "r") as f:
        data = [line.strip().split(' ') for line in f.readlines()]
    return data

class node:
    def __init__(self, name, type, size=-1, children=None):
        self.name = name
        self.size = int(size)
        self.type = type
        self.children = children if children is not None else []


    def add_child(self, path, child):
        current = self
        for p in path.split('/'):
            for c in current.children:
                if c.name == p:
                    current = c
                    break

        
        # for c in self.children:
        #     if c.name == child.name:
        #         return # child already exist...
        #
        current.children.append(child)

    def get_size(self):
        if self.size == -1:
            total = 0
            for child in self.children:
                total += child.get_size()
            self.size = total
            return total

        else:
            return self.size

    def get_files_less_than(self, limit, files=None):
        if files is None:
            files = []

        if self.get_size() <= limit:
            files.append(self)

        for child in self.children:
            child.get_files_less_than(limit, files = files)
        
        return files
        

    def get_files_more_than(self, limit, files=None):
        if files is None:
            files = []

        if self.get_size() >= limit:
            files.append(self)

        for child in self.children:
            files = child.get_files_more_than(limit, files = files)
        
        return files

    def getprint(self, indents=0):
        string = '\t'*indents + f'{self.name} ({self.size})'

        for child in self.children:
            string += '\n' + '\t'*(indents+1) + child.getprint(indents+1)

        return string
        



def cd(current_directory, directory):
    print("Change Directory to", directory)
    if directory == "/":
        return "root"
    elif directory == "..":
        pos = current_directory.rfind('/')
        return current_directory[:pos]
    else:
        return current_directory + '/' + directory

def ls_and_add_to_node(current_directory, inputs, idx, rootnode):
    for i in range(idx+1, len(inputs)):
        line = inputs[i]
        if line[0] == '$':
            processed_rows_count = i - (idx+1)
            return processed_rows_count
        elif line[0] == 'dir':
            print("Dir found: ", line)
            rootnode.add_child(current_directory, node(line[1], 'DIRECTORY'))
        else:
            print("File found: ", line)
            rootnode.add_child(current_directory, node(line[1], 'FILE', size=line[0]))


    processed_rows_count = len(inputs) - (idx+1)
    return processed_rows_count



def main(file):
    print(f"Starting run for {file}")
    input = getInput(file)
    for line in input:
        print(line)

    current_directory = ""
    tree = node("root", "DIRECTORY")
    i = 0
    while i < len(input):
        line = input[i]
        if line[0] == '$':
            if line[1] == 'cd':
                directory = line[2]
                current_directory = cd(current_directory, directory)
            if line[1] == 'ls':
                skip = ls_and_add_to_node(current_directory, input, i, tree)
                i += skip
        else:
            print("PROBLEM:", i)
        i += 1
        

    answer = 0

    total_space = 70000000
    space_required = 30000000 - (total_space - tree.get_size())
    if space_required < 0:
        space_required = 0
    print(tree.getprint())
    print(f'{space_required=}')
    possible_to_delete = []
    files = tree.get_files_more_than(space_required)
    for file in files:
        if file.type == 'DIRECTORY':
            print(file.name, file.get_size())
            possible_to_delete.append(file.get_size())

    possible_to_delete = sorted(possible_to_delete)
    print(f'{possible_to_delete=}')
    answer = possible_to_delete[0]

    print(f"Answer: {answer}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        main(arg)
