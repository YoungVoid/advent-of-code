import java.nio.file.*;
import java.util.*;

class Day03 {
	public static void main(String[] args) {
		for (String file : args) {
			System.out.println("Starting run for " + file);
			System.out.println("Answer: " + getAnswer(file));
		}
	}

	public static int getAnswer(String file) {
		int answer = 0;

		List<String> input = getInput(file);
		for (String line : input) {
			System.out.println(line);
		}

		for (String line : input) {
			String part1 = line.substring(0, line.length()/2);
			String part2 = line.substring(line.length()/2);
			char c1, c2;
			c1 = '1'; // just init it
			start:
			for (int i = 0; i < part1.length(); i++) {
				c1 = part1.charAt(i);
				for (int j = 0; j < part2.length(); j++) {
					c2 = part2.charAt(j);
					if (c1 == c2) {
						break start;
					}
				}
			}
			answer += getPriority(c1);
			System.out.println(part1 + "   +   " + part2 + "   =   " + c1 + "(" + getPriority(c1) + ")");
		}

		return answer;
	}

	public static List<String> getInput(String file) {

		List<String> lines = new ArrayList<String>(); 
		try {
			lines = Files.readAllLines(Path.of(file));
		} catch (Exception e) {
			System.out.println("Could not read file: ");
			System.out.println(e.getMessage());
			System.out.println(e.getCause());
		}

		return lines;
	}

	public static int getPriority(char c) {
		
		if (c >= 'a' && c <= 'z') { return c - 'a' + 1; }
		else if (c >= 'A' && c <= 'Z') { return c - 'A' + 1 + 26; }
		return -1;

	}
}
