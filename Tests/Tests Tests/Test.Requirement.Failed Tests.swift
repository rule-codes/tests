import Testing
import Tests_Test_Support
import Text

extension Test::Test.Requirement.Failed {
    @Suite
    struct `Failed Tests` {
        @Suite struct Unit {}
    }
}

// MARK: - Unit

extension Test::Test.Requirement.Failed.`Failed Tests`.Unit {
    @Test
    func `init stores message and sourceLocation`() {
        let location = Source.Location(
            fileID: "Module/File.swift",
            line: 42,
            column: 5
        )
        let message = Test::Test.Text("requirement not met")
        let failed = Test::Test.Requirement.Failed(
            message: message,
            sourceLocation: location
        )
        #expect(failed.message.plain == "requirement not met")
        #expect(failed.sourceLocation.line == 42)
        #expect(failed.sourceLocation.column == 5)
    }

    @Test
    func `description contains message text`() {
        let location = Source.Location(
            fileID: "Module/File.swift",
            line: 10,
            column: 1
        )
        let failed = Test::Test.Requirement.Failed(
            message: Test::Test.Text("expected true"),
            sourceLocation: location
        )
        #expect(failed.description.contains("expected true"))
    }

    @Test
    func `description contains source location`() {
        let location = Source.Location(
            fileID: "Module/File.swift",
            line: 99,
            column: 3
        )
        let failed = Test::Test.Requirement.Failed(
            message: Test::Test.Text("failed"),
            sourceLocation: location
        )
        let desc = failed.description
        #expect(desc.contains("99"))
    }
}
