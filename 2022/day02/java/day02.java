import java.nio.file.*;
import java.util.*;

class Day02 {
	public static final Map<String, String> mapping = Map.of(
			"A", "ROCK",
			"B", "PAPER",
			"C", "SCISSORS",
			"X", "ROCK",
			"Y", "PAPER",
			"Z", "SCISSORS"
			);
	public static final Map<String, Integer> shapeScore = Map.of(
			"ROCK", 1,
			"PAPER", 2,
			"SCISSORS", 3
			);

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
			String[] split = line.split(" ");
			String opponentChoice = mapping.get(split[0]);
			String yourChoice = mapping.get(split[1]);
			answer += getScore(opponentChoice, yourChoice);
		}

		return answer;
	}

	public static List<String> getInput(String file) {

		List<String> lines = new ArrayList<String>(); 
		try {
			lines = Files.readAllLines(Path.of(file));
		} catch (Exception e) {
			System.out.println("Could not read file: " + e);
		}

		return lines;
	}

	public static int getScore(String opponentChoice, String yourChoice) {
		int score = 0;

		score += shapeScore.get(yourChoice);

		String outcome = getOutcome(opponentChoice, yourChoice);

		if (outcome.equals("WIN")) {
			score += 6;
		} else if (outcome.equals("DRAW")) {
			score += 3;
		}
		return score;
	}
	
	public static String getOutcome(String opponentChoice, String yourChoice) {
		if (opponentChoice.equals(yourChoice)) {
			return "DRAW";
		}
		if (opponentChoice.equals("ROCK")) {
			if (yourChoice.equals("PAPER")) {
				return "WIN";
			} else {
				return "LOSE";
			}
		} else if (opponentChoice.equals("PAPER")) {
			if (yourChoice.equals("SCISSORS")) {
				return "WIN";
			} else {
				return "LOSE";
			}
		} else { // scissors
			if (yourChoice.equals("ROCK")) {
				return "WIN";
			} else {
				return "LOSE";
			}
		}
	}
}
