import Foundation

enum TriviaAPIError: LocalizedError {
    case invalidURL
    case networkFailure(Error)
    case invalidHTTPStatus(Int)
    case emptyOrMalformedData
    case apiResponseError(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The Web Service endpoint URL is invalid."
        case .networkFailure(let error):
            return "Network unavailable: \(error.localizedDescription)"
        case .invalidHTTPStatus(let code):
            return "Server returned unexpected status code (\(code))."
        case .emptyOrMalformedData:
            return "The server returned empty or unreadable question data."
        case .apiResponseError(let code):
            return "Trivia API could not supply questions right now (code \(code))."
        }
    }
}

private struct OpenTriviaResponse: Decodable {
    let responseCode: Int
    let results: [OpenTriviaItem]

    enum CodingKeys: String, CodingKey {
        case responseCode = "response_code"
        case results
    }
}

private struct OpenTriviaItem: Decodable {
    let difficulty: String
    let question: String
    let correctAnswer: String
    let incorrectAnswers: [String]

    enum CodingKeys: String, CodingKey {
        case difficulty
        case question
        case correctAnswer = "correct_answer"
        case incorrectAnswers = "incorrect_answers"
    }
}

final class TriviaAPIService {
    static let shared = TriviaAPIService()

    private let session: URLSession
    // Category 18 = Science: Computers
    private let endpointURLString = "https://opentdb.com/api.php?amount=5&category=18&type=multiple"

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 12
        config.timeoutIntervalForResource = 15
        self.session = URLSession(configuration: config)
    }

    func fetchLiveQuestions() async throws -> [Question] {
        guard let url = URL(string: endpointURLString) else {
            throw TriviaAPIError.invalidURL
        }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw TriviaAPIError.networkFailure(error)
        }

        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw TriviaAPIError.invalidHTTPStatus(httpResponse.statusCode)
        }

        guard !data.isEmpty else {
            throw TriviaAPIError.emptyOrMalformedData
        }

        let decoded: OpenTriviaResponse
        do {
            decoded = try JSONDecoder().decode(OpenTriviaResponse.self, from: data)
        } catch {
            throw TriviaAPIError.emptyOrMalformedData
        }

        guard decoded.responseCode == 0 else {
            throw TriviaAPIError.apiResponseError(decoded.responseCode)
        }

        let mapped: [Question] = decoded.results.compactMap { item in
            let questionText = decodeHTMLEntities(item.question)
            let correct = decodeHTMLEntities(item.correctAnswer)
            let incorrect = item.incorrectAnswers.map(decodeHTMLEntities)

            guard !questionText.isEmpty, !correct.isEmpty, !incorrect.isEmpty else {
                return nil
            }

            var options = incorrect + [correct]
            options.shuffle()
            guard let correctIdx = options.firstIndex(of: correct) else { return nil }

            let difficulty: Difficulty
            switch item.difficulty.lowercased() {
            case "easy": difficulty = .easy
            case "hard": difficulty = .hard
            default: difficulty = .medium
            }

            return Question(
                text: questionText,
                options: options,
                correctAnswerIndex: correctIdx,
                explanation: "Verified answer from Open Trivia DB (Computer Science): \(correct).",
                category: .generalTech,
                difficulty: difficulty,
                hint: "Fetched live via URLSession from Open Trivia DB."
            )
        }

        guard !mapped.isEmpty else {
            throw TriviaAPIError.emptyOrMalformedData
        }
        return mapped
    }

    private func decodeHTMLEntities(_ text: String) -> String {
        var result = text
        let entities: [(String, String)] = [
            ("&quot;", "\""),
            ("&#039;", "'"),
            ("&apos;", "'"),
            ("&amp;", "&"),
            ("&lt;", "<"),
            ("&gt;", ">"),
            ("&ldquo;", "\""),
            ("&rdquo;", "\""),
            ("&rsquo;", "'"),
            ("&lsquo;", "'"),
            ("&ndash;", "-"),
            ("&mdash;", "-"),
            ("&deg;", "°")
        ]
        for (entity, replacement) in entities {
            result = result.replacingOccurrences(of: entity, with: replacement)
        }
        return result
    }
}

