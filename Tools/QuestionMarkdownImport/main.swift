import Foundation

// One-time importer for the approved Markdown question export.
// The shuffle seed is intentionally fixed so repeated imports produce byte-identical JSON.
let shuffleSeed: UInt64 = 0x28_2026_1205

struct SourceQuestion {
    let bookID: String
    let bookName: String
    let chapter: Int
    let prompt: String
    let options: [String]
    let answer: Int
    let reference: String
    let lesson: String
    let difficulty: String
    let format: String
    let source: String
}

struct JSONQuestion: Codable {
    let bookID: String
    let chapter: Int
    let prompt: String
    let options: [String]
    let answer: Int
    let reference: String
    let translation: String
    let reviewed: Bool
    let lesson: String
    let difficulty: String
    let format: String
}

struct BookDefinition {
    let name: String
    let id: String
    let chapters: Int
}

struct ParseResult {
    var questions: [SourceQuestion] = []
    var warnings: [String] = []
    var failures: [String] = []
    var headings: [(file: String, line: Int, name: String, chapter: Int)] = []
    var files: [String: Int] = [:]
    var chapters: Set<String> = []
    var formats: [String: Int] = [:]
    var difficulties: [String: Int] = [:]
    var beforeLetters: [String: Int] = ["A": 0, "B": 0, "C": 0, "D": 0]
}

let bookTuples: [(String, String, Int)] = [
    ("Genesis", "genesis", 50), ("Exodus", "exodus", 40), ("Leviticus", "leviticus", 27),
    ("Numbers", "numbers", 36), ("Deuteronomy", "deuteronomy", 34), ("Joshua", "joshua", 24),
    ("Judges", "judges", 21), ("Ruth", "ruth", 4), ("1 Samuel", "1samuel", 31),
    ("2 Samuel", "2samuel", 24), ("1 Kings", "1kings", 22), ("2 Kings", "2kings", 25),
    ("1 Chronicles", "1chronicles", 29), ("2 Chronicles", "2chronicles", 36), ("Ezra", "ezra", 10),
    ("Nehemiah", "nehemiah", 13), ("Esther", "esther", 10), ("Job", "job", 42),
    ("Psalm", "psalms", 150), ("Proverbs", "proverbs", 31), ("Ecclesiastes", "ecclesiastes", 12),
    ("Song of Songs", "songofsongs", 8), ("Isaiah", "isaiah", 66), ("Jeremiah", "jeremiah", 52),
    ("Lamentations", "lamentations", 5), ("Ezekiel", "ezekiel", 48), ("Daniel", "daniel", 12),
    ("Hosea", "hosea", 14), ("Joel", "joel", 3), ("Amos", "amos", 9), ("Obadiah", "obadiah", 1),
    ("Jonah", "jonah", 4), ("Micah", "micah", 7), ("Nahum", "nahum", 3), ("Habakkuk", "habakkuk", 3),
    ("Zephaniah", "zephaniah", 3), ("Haggai", "haggai", 2), ("Zechariah", "zechariah", 14),
    ("Malachi", "malachi", 4), ("Matthew", "matthew", 28), ("Mark", "mark", 16),
    ("Luke", "luke", 24), ("John", "john", 21), ("Acts", "acts", 28), ("Romans", "romans", 16),
    ("1 Corinthians", "1corinthians", 16), ("2 Corinthians", "2corinthians", 13), ("Galatians", "galatians", 6),
    ("Ephesians", "ephesians", 6), ("Philippians", "philippians", 4), ("Colossians", "colossians", 4),
    ("1 Thessalonians", "1thessalonians", 5), ("2 Thessalonians", "2thessalonians", 3),
    ("1 Timothy", "1timothy", 6), ("2 Timothy", "2timothy", 4), ("Titus", "titus", 3),
    ("Philemon", "philemon", 1), ("Hebrews", "hebrews", 13), ("James", "james", 5),
    ("1 Peter", "1peter", 5), ("2 Peter", "2peter", 3), ("1 John", "1john", 5),
    ("2 John", "2john", 1), ("3 John", "3john", 1), ("Jude", "jude", 1), ("Revelation", "revelation", 22)
]

let books = bookTuples.map { BookDefinition(name: $0.0, id: $0.1, chapters: $0.2) }
var bookByName = Dictionary(uniqueKeysWithValues: books.map { ($0.name, $0) })
bookByName["Psalms"] = bookByName["Psalm"]

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let sourceURL = root.appendingPathComponent(argumentValue("--source") ?? "Updated Questions")
let outputURL = root.appendingPathComponent(argumentValue("--output") ?? "QuestionStaging")
let summaryURL = outputURL.appendingPathComponent("summary.txt")

func argumentValue(_ name: String) -> String? {
    guard let index = CommandLine.arguments.firstIndex(of: name), index + 1 < CommandLine.arguments.count else { return nil }
    return CommandLine.arguments[index + 1]
}

func clean(_ raw: String) -> String {
    var value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if value.hasSuffix("\\") { value.removeLast() }
    return value.trimmingCharacters(in: .whitespacesAndNewlines)
        .replacingOccurrences(of: #"\_"#, with: "_")
        .replacingOccurrences(of: #"\!"#, with: "!")
}

func match(_ pattern: String, _ value: String) -> [String]? {
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
    let range = NSRange(value.startIndex..<value.endIndex, in: value)
    guard let result = regex.firstMatch(in: value, range: range) else { return nil }
    return (0..<result.numberOfRanges).map { index in
        let matchRange = result.range(at: index)
        guard matchRange.location != NSNotFound, let swiftRange = Range(matchRange, in: value) else { return "" }
        return String(value[swiftRange])
    }
}

func nextNonEmptyLine(after index: Int, in lines: [String]) -> (index: Int, line: String)? {
    var candidate = index + 1
    while candidate < lines.count {
        if !lines[candidate].isEmpty { return (candidate, lines[candidate]) }
        candidate += 1
    }
    return nil
}

func parseOptions(_ line: String) -> [String] {
    guard let regex = try? NSRegularExpression(pattern: #"([A-D])\)\s+(.*?)(?=\s+[A-D]\)\s+|$)"#) else { return [] }
    let range = NSRange(line.startIndex..<line.endIndex, in: line)
    return regex.matches(in: line, range: range).compactMap { result in
        guard result.numberOfRanges > 2, let textRange = Range(result.range(at: 2), in: line) else { return nil }
        return String(line[textRange]).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

func normalizedBlankPrompt(_ prompt: String) -> String {
    var result = prompt.replacingOccurrences(of: #"_+"#, with: "____", options: .regularExpression)
    if let first = result.range(of: "____") {
        while let next = result.range(of: "____", range: first.upperBound..<result.endIndex) {
            result.replaceSubrange(next, with: "")
        }
    }
    result = result.replacingOccurrences(of: #"____\s+([.,;:?!”’)])"#, with: "____$1", options: .regularExpression)
    return result.replacingOccurrences(of: #" {2,}"#, with: " ", options: .regularExpression)
}

func normalizedFillAnswer(_ answer: String) -> String {
    answer.replacingOccurrences(of: #"\s*\([^)]*\)"#, with: "", options: .regularExpression)
        .replacingOccurrences(of: ";", with: " ")
        .split(whereSeparator: \ .isWhitespace)
        .joined(separator: " ")
}

func answerAndLesson(_ line: String) -> (answer: String, lesson: String)? {
    guard line.hasPrefix("Answer: ") else { return nil }
    let body = String(line.dropFirst("Answer: ".count))
    guard let period = body.firstIndex(of: ".") else { return nil }
    let answer = String(body[..<period]).trimmingCharacters(in: .whitespaces)
    let rest = body[body.index(after: period)...].trimmingCharacters(in: .whitespaces)
    return (answer, String(rest))
}

func trueFalseAnswerAndLesson(_ line: String) -> (answer: String, lesson: String)? {
    guard line.hasPrefix("Answer: ") else { return nil }
    let body = String(line.dropFirst("Answer: ".count))
    for value in ["True", "False"] {
        if body == value { return (value, "") }
        if body.hasPrefix("\(value).") {
            return (value, String(body.dropFirst(value.count + 1)).trimmingCharacters(in: .whitespaces))
        }
        if body.hasPrefix("\(value),") {
            return (value, String(body.dropFirst(value.count + 1)).trimmingCharacters(in: .whitespaces))
        }
    }
    return nil
}

func reference(for prompt: String, bookName: String, chapter: Int) -> String {
    let pattern = #"\(([^()]*(?:\([^()]*\)[^()]*)?)\)"#
    let references = (try? NSRegularExpression(pattern: pattern))?.matches(
        in: prompt, range: NSRange(prompt.startIndex..<prompt.endIndex, in: prompt)
    ).compactMap { result -> String? in
        guard let range = Range(result.range(at: 1), in: prompt) else { return nil }
        return String(prompt[range]).trimmingCharacters(in: .whitespaces)
    } ?? []
    guard let raw = references.last, !raw.isEmpty else { return "\(bookName) \(chapter)" }
    if raw.range(of: #"^\d+:"#, options: .regularExpression) != nil {
        return "\(bookName) \(raw)"
    }
    let withoutLead = raw.replacingOccurrences(of: #"^(see also|see)\s+"#, with: "", options: .regularExpression)
    return withoutLead.isEmpty ? "\(bookName) \(chapter)" : withoutLead
}

func parseFile(_ url: URL, result: inout ParseResult) {
    guard let raw = try? String(contentsOf: url, encoding: .utf8) else {
        result.failures.append("\(url.lastPathComponent): unable to read UTF-8")
        return
    }
    var lines: [String] = []
    for rawLine in raw.components(separatedBy: .newlines) {
        let line = clean(rawLine)
        guard line.hasPrefix("Q") || line.hasPrefix("**Q") else {
            lines.append(line)
            continue
        }
        let answerParts = line.components(separatedBy: " Answer: ")
        guard answerParts.count > 1 else {
            lines.append(line)
            continue
        }
        let beforeAnswer = answerParts[0]
        let answerLine = "Answer: " + answerParts.dropFirst().joined(separator: " Answer: ")
        let optionParts = beforeAnswer.components(separatedBy: " A)")
        if optionParts.count == 2 {
            lines.append(optionParts[0])
            lines.append("A)" + optionParts[1])
        } else {
            lines.append(beforeAnswer)
        }
        lines.append(answerLine)
    }
    var currentBook: BookDefinition?
    var currentChapter: Int?
    var index = 0

    while index < lines.count {
        let line = lines[index]
        if let heading = match(#"^## (.+?) (\d+)$"#, line), let chapter = Int(heading[2]) {
            guard let book = bookByName[heading[1]] else {
                result.failures.append("\(url.lastPathComponent):\(index + 1): unmatched book heading \"\(heading[1])\"")
                index += 1
                continue
            }
            guard chapter >= 1 && chapter <= book.chapters else {
                result.failures.append("\(url.lastPathComponent):\(index + 1): chapter \(chapter) is outside \(book.name)")
                index += 1
                continue
            }
            currentBook = book
            currentChapter = chapter
            result.headings.append((url.lastPathComponent, index + 1, book.name, chapter))
            result.chapters.insert("\(book.id):\(chapter)")
            index += 1
            continue
        }

        guard let question = match(#"^\*{0,2}Q\d+\. (Multiple choice|True or false|Fill in the blank): (.*?)\*{0,2} (Easy|Medium|Hard)$"#, line) else {
            index += 1
            continue
        }
        guard let book = currentBook, let chapter = currentChapter else {
            result.failures.append("\(url.lastPathComponent):\(index + 1): question before a chapter heading")
            index += 1
            continue
        }

        let type = question[1]
        let difficulty = question[3].lowercased()
        let rawPrompt = question[2].replacingOccurrences(of: #"^True or false:\s*"#, with: "", options: .regularExpression)
        let prompt = type == "Fill in the blank" ? normalizedBlankPrompt(rawPrompt) : rawPrompt
        let source = "\(url.lastPathComponent):\(index + 1)"
        guard let next = nextNonEmptyLine(after: index, in: lines) else {
            result.failures.append("\(source): missing answer")
            index += 1
            continue
        }

        var options: [String]
        var answer: Int
        var lesson: String
        var consumed = next.index

        if type == "Multiple choice" {
            let parsedOptions = parseOptions(next.line)
            guard parsedOptions.count == 4,
                  let answerLine = nextNonEmptyLine(after: next.index, in: lines),
                  let parsedAnswer = answerAndLesson(answerLine.line),
                  parsedAnswer.answer.count == 1,
                  let letter = parsedAnswer.answer.first,
                  ["A", "B", "C", "D"].contains(String(letter)) else {
                result.failures.append("\(source): malformed multiple-choice block")
                index += 1
                continue
            }
            options = parsedOptions
            answer = Int(letter.asciiValue! - Character("A").asciiValue!)
            let expectedPrefix = "\(options[answer])."
            let answerBody = String(answerLine.line.dropFirst("Answer: ".count))
            let afterLetter = String(answerBody.dropFirst(3))
            if afterLetter.hasPrefix(expectedPrefix) {
                lesson = String(afterLetter.dropFirst(expectedPrefix.count)).trimmingCharacters(in: .whitespaces)
            } else {
                lesson = parsedAnswer.lesson
                result.warnings.append("\(source): repeated option does not exactly match option \(parsedAnswer.answer): \(answerLine.line)")
            }
            result.beforeLetters[String(letter), default: 0] += 1
            consumed = answerLine.index
        } else if type == "True or false" {
            var answerLine = next
            if next.line.hasPrefix("A)") {
                let supplied = parseOptions(next.line)
                guard supplied == ["True", "False"] || supplied == ["False", "True"],
                      let following = nextNonEmptyLine(after: next.index, in: lines) else {
                    result.failures.append("\(source): true/false options must contain exactly True and False: \(supplied)")
                    index += 1
                    continue
                }
                answerLine = following
            }
            guard let parsedAnswer = trueFalseAnswerAndLesson(answerLine.line) ?? answerAndLesson(answerLine.line) else {
                result.failures.append("\(source): malformed true/false answer")
                index += 1
                continue
            }
            options = ["True", "False"]
            if parsedAnswer.answer == "True" || parsedAnswer.answer == "False" {
                answer = parsedAnswer.answer == "True" ? 0 : 1
                lesson = parsedAnswer.lesson
            } else if parsedAnswer.answer == "A" || parsedAnswer.answer == "B" {
                let answerBody = String(answerLine.line.dropFirst("Answer: ".count))
                let afterLetter = String(answerBody.dropFirst(3))
                let answerText: String
                if afterLetter.hasPrefix("True.") {
                    answerText = "True."
                    answer = 0
                } else if afterLetter.hasPrefix("False.") {
                    answerText = "False."
                    answer = 1
                } else {
                    result.failures.append("\(source): true/false letter answer does not match its text")
                    index += 1
                    continue
                }
                lesson = String(afterLetter.dropFirst(answerText.count)).trimmingCharacters(in: .whitespaces)
            } else {
                result.failures.append("\(source): true/false answer must be True, False, A, or B")
                index += 1
                continue
            }
            consumed = answerLine.index
        } else {
            guard let parsedAnswer = answerAndLesson(next.line) else {
                result.failures.append("\(source): malformed fill-in answer")
                index += 1
                continue
            }
            options = [normalizedFillAnswer(parsedAnswer.answer)]
            answer = 0
            lesson = parsedAnswer.lesson
        }

        result.questions.append(SourceQuestion(bookID: book.id, bookName: book.name, chapter: chapter,
                                               prompt: prompt, options: options, answer: answer,
                                               reference: reference(for: rawPrompt, bookName: book.name, chapter: chapter),
                                               lesson: lesson, difficulty: difficulty,
                                               format: type == "Multiple choice" ? "multipleChoice" :
                                                   type == "True or false" ? "trueFalse" : "fillInBlank",
                                               source: source))
        result.files[url.lastPathComponent, default: 0] += 1
        result.formats[type, default: 0] += 1
        result.difficulties[difficulty, default: 0] += 1
        index = consumed + 1
    }
}

struct SeededGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

func shuffledTargets(count: Int, seed: UInt64) -> [Int] {
    var values = Array(repeating: 0, count: count / 4)
        + Array(repeating: 1, count: count / 4)
        + Array(repeating: 2, count: count / 4)
        + Array(repeating: 3, count: count - (count / 4) * 3)
    var generator = SeededGenerator(state: seed)
    if values.count > 1 {
        for index in stride(from: values.count - 1, through: 1, by: -1) {
            let swapIndex = Int(generator.next() % UInt64(index + 1))
            values.swapAt(index, swapIndex)
        }
    }
    return values
}

func shuffledQuestion(_ question: SourceQuestion, target: Int) -> SourceQuestion {
    guard question.format == "multipleChoice", target != question.answer else { return question }
    let correctText = question.options[question.answer]
    var remaining = question.options.enumerated().filter { $0.offset != question.answer }.map(\.element)
    var options = [String](repeating: "", count: 4)
    options[target] = correctText
    for index in 0..<4 where options[index].isEmpty {
        options[index] = remaining.removeFirst()
    }
    return SourceQuestion(bookID: question.bookID, bookName: question.bookName, chapter: question.chapter,
                          prompt: question.prompt, options: options, answer: target,
                          reference: question.reference, lesson: question.lesson,
                          difficulty: question.difficulty, format: question.format, source: question.source)
}

func jsonQuestion(_ question: SourceQuestion) -> JSONQuestion {
    JSONQuestion(bookID: question.bookID, chapter: question.chapter, prompt: question.prompt,
                 options: question.options, answer: question.answer, reference: question.reference,
                 translation: "", reviewed: true, lesson: question.lesson,
                 difficulty: question.difficulty, format: question.format)
}

func counts(_ questions: [SourceQuestion]) -> [String: Int] {
    var values = ["A": 0, "B": 0, "C": 0, "D": 0]
    for question in questions where question.format == "multipleChoice" {
        values[String(Character(UnicodeScalar(question.answer + 65)!)), default: 0] += 1
    }
    return values
}

func write(_ data: Data, to url: URL) throws {
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try data.write(to: url, options: .atomic)
}

let sourceFiles = try FileManager.default.contentsOfDirectory(at: sourceURL, includingPropertiesForKeys: nil)
    .filter { $0.pathExtension.lowercased() == "md" }
    .sorted { $0.lastPathComponent < $1.lastPathComponent }
guard sourceFiles.count == 8 else { fatalError("Expected 8 Markdown files, found \(sourceFiles.count)") }

var parsed = ParseResult()
for file in sourceFiles { parseFile(file, result: &parsed) }
guard parsed.failures.isEmpty else {
    print(parsed.failures.joined(separator: "\n"))
    exit(2)
}
if parsed.questions.count != 9512 {
    print("Expected 9512 questions, found \(parsed.questions.count)")
    exit(2)
}
guard parsed.headings.count == 1189 else { fatalError("Expected 1189 chapter headings, found \(parsed.headings.count)") }
guard parsed.chapters.count == 1189 else { fatalError("Expected 1189 distinct chapters, found \(parsed.chapters.count)") }

let targets: [Int]
if CommandLine.arguments.contains("--no-shuffle") {
    targets = parsed.questions.filter { $0.format == "multipleChoice" }.map(\.answer)
} else {
    targets = shuffledTargets(count: parsed.questions.filter { $0.format == "multipleChoice" }.count, seed: shuffleSeed)
}
var targetIndex = 0
var shuffled: [SourceQuestion] = []
for question in parsed.questions {
    if question.format == "multipleChoice" {
        shuffled.append(shuffledQuestion(question, target: targets[targetIndex]))
        targetIndex += 1
    } else {
        shuffled.append(question)
    }
}

try? FileManager.default.removeItem(at: outputURL)
try FileManager.default.createDirectory(at: outputURL, withIntermediateDirectories: true)
let encoder = JSONEncoder()
encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
let grouped = Dictionary(grouping: shuffled, by: \.bookID)
let originalGrouped = Dictionary(grouping: parsed.questions, by: \.bookID)
var afterLetters = ["A": 0, "B": 0, "C": 0, "D": 0]
for question in shuffled where question.format == "multipleChoice" {
    afterLetters[String(Character(UnicodeScalar(question.answer + 65)!)), default: 0] += 1
}

for book in books {
    guard let questions = grouped[book.id] else { fatalError("No questions for \(book.id)") }
    let data = try encoder.encode(questions.map(jsonQuestion))
    try write(data, to: outputURL.appendingPathComponent("\(book.id).json"))
}

var summary: [String] = []
summary.append("Question Markdown import summary")
summary.append("shuffleSeed=\(shuffleSeed)")
summary.append("shuffleMode=\(CommandLine.arguments.contains("--no-shuffle") ? "disabled" : "balanced")")
summary.append("sourceFiles=\(sourceFiles.count)")
summary.append("questions=\(parsed.questions.count)")
summary.append("chapters=\(parsed.chapters.count)")
summary.append("formats=" + parsed.formats.keys.sorted().map { "\($0)=\(parsed.formats[$0]!)" }.joined(separator: ", "))
summary.append("difficulties=" + parsed.difficulties.keys.sorted().map { "\($0)=\(parsed.difficulties[$0]!)" }.joined(separator: ", "))
summary.append("lettersBefore=" + ["A", "B", "C", "D"].map { "\($0)=\(parsed.beforeLetters[$0]!)" }.joined(separator: ", "))
summary.append("lettersAfter=" + ["A", "B", "C", "D"].map { "\($0)=\(afterLetters[$0]!)" }.joined(separator: ", "))
summary.append("questionsPerFile=")
for file in sourceFiles { summary.append("  \(file.lastPathComponent)=\(parsed.files[file.lastPathComponent, default: 0])") }
summary.append("questionsPerBook=")
for book in books { summary.append("  \(book.id)=\(grouped[book.id]?.count ?? 0)") }
summary.append("warnings=\(parsed.warnings.count)")
for warning in parsed.warnings { summary.append("  \(warning)") }
try write(summary.joined(separator: "\n").data(using: .utf8)!, to: summaryURL)

print(summary.joined(separator: "\n"))
