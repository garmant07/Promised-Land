enum ScriptureReferenceDisplayFormatter {
    static func reference(base: String, runs: [ScriptureVerseRun]) -> String {
        guard !runs.isEmpty else { return base }

        let suffix = runs
            .map { run in
                run.start == run.end ? "\(run.start)" : "\(run.start)–\(run.end)"
            }
            .joined(separator: ", ")

        return "\(base):\(suffix)"
    }
}
