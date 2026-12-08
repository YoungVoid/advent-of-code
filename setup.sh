#!/usr/bin/env bash
set -e

if [[ "$1" == "" ]] then 
	echo "Need a year: ie \`./setup.sh 2026 day01 odin\`"
	exit 1
fi
if [[ "$2" == "" ]] then 
	echo "Need a day: ie \`./setup.sh 2026 day01 odin\`"
	exit 1
fi

language=${3,,}
if [[ "$3" == "" ]] then 
	echo "Need a language: ie \`./setup.sh 2026 day01 odin\`"
	echo "Defaulting to Odin"
	language="odin"
fi

year=${1,,}
day=${2,,}
language=${3,,}
day_num=${day:3:2}
day_num_no_lead_zeroes=$(echo "$day_num" | sed 's/^0*//') # non-bash way, but makes more sense for me
echo $day_num_no_lead_zeroes

echo "Setting up $year $day"

mkdir -p ./$year/$day/

if [[ $language == "odin" ]] then
	cp ./templates/template.odin ./$year/$day/$day.odin
	sed -i "1s/dayxx/$day/" ./$year/$day/$day.odin 
fi

cp ./templates/build.sh ./$year/$day/build.sh

if [[ -f "./input/$year-$day.input" ]] then
	echo "Input can be found at ./input/$year-$day.input"
	# cp ./input/$year-$day.input ./$year/$day/$day.input
	ln -s ../../input/$year-$day.input ./$year/$day/$day.input
else

	echo "Fetching details from adventofcode.com"
	# not worth getting the page, since we need to login to give first part answer to get second part, so either need to manually do or script a way to update the md. Instead, just going to open the page in the browser automatically at the end of script.
	# curl https://adventofcode.com/$year/day/$day_num_no_lead_zeroes > ./$day/$day.md
	curl -H "Cookie: $(cat ./aoc-auth.secret)" https://adventofcode.com/$year/day/$day_num_no_lead_zeroes/input > ./input/$year-$day.input

	if [[ $(cat ./input/$year-$day.input) == "Puzzle inputs differ by user.  Please log in to get your puzzle input." ]] then
		echo "Failed to get input, cookie invalid"
	else
		ln -s ../../input/$year-$day.input ./$year/$day/$day.input
	fi

	# cp ./input/$year-$day.input ./$year/$day/$day.input
fi

echo "Setup finished, opening browser page and Neovim"

cd $year/$day

# Open page in browser
brave https://adventofcode.com/$year/day/$day_num_no_lead_zeroes

# Open Neovim with the main file and the input file open side by side
if [[ $language == "odin" ]] then
	nvim -O2 $day.odin $day.input
fi
