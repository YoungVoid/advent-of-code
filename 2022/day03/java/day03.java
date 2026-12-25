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

		for (int cursor = 0; cursor <= input.size()-3; cursor += 3) {
			String line1 = input.get(cursor);
			String line2 = input.get(cursor+1);
			String line3 = input.get(cursor+2);
			List<Character> possibleCharacters = new ArrayList<>();
			char c1, c2;
			for (int i = 0; i < line1.length(); i++) {
				c1 = line1.charAt(i);
				for (int j = 0; j < line2.length(); j++) {
					c2 = line2.charAt(j);
					if (c1 == c2) {
						possibleCharacters.add(c1);
					}
				}
			}
			char c3;
			c3 = '1'; // just init it
			for (int i = 0; i < line3.length(); i++) {
				c3 = line3.charAt(i);
				if (possibleCharacters.contains(c3)) {
					break;
				}
			}
			answer += getPriority(c3);
			System.out.println(line1);
			System.out.println(line2);
			System.out.println(line3);
			System.out.println(c3 + " : " + getPriority(c3));
			System.out.println();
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
