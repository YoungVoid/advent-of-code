import java.nio.file.*;
import java.util.*;

class Day02 {
	public static final Map<String, String> mapping = Map.of(
			"A", "ROCK",
			"B", "PAPER",
			"C", "SCISSORS",
			"X", "LOSE",
			"Y", "DRAW",
			"Z", "WIN"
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
			String outcome  = mapping.get(split[1]);
			String yourChoice = getShapeForOutcome(opponentChoice, outcome);
			answer += getScore(opponentChoice, yourChoice, outcome);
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

	public static int getScore(String opponentChoice, String yourChoice, String outcome) {
		int score = 0;

		score += shapeScore.get(yourChoice);

		if (outcome.equals("WIN")) {
			score += 6;
		} else if (outcome.equals("DRAW")) {
			score += 3;
		}
		return score;
	}
	
	public static String getShapeForOutcome(String opponentChoice, String outcome) {
		if (outcome.equals("DRAW")) {
			return opponentChoice;
		}
		if (outcome.equals("WIN")) {
			if (opponentChoice.equals("ROCK")) {
				return "PAPER";
			} else if (opponentChoice.equals("PAPER")) {
				return "SCISSORS";
			} else { // SCISSORS
				return "ROCK";
			}
		} else { // LOSE
			if (opponentChoice.equals("ROCK")) {
				return "SCISSORS";
			} else if (opponentChoice.equals("PAPER")) {
				return "ROCK";
			} else { // SCISSORS
				return "PAPER";
			}
		}
	}
}
