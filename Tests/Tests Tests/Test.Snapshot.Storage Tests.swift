import File_System
import Testing
import Tests_Test_Support

extension Test::Test.Snapshot.Storage {
    @Suite
    struct `Storage Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

// MARK: - Unit

extension Test::Test.Snapshot.Storage.`Storage Tests`.Unit {
    @Test
    func `path is flat under .snapshots by default`() {
        let path = Test::Test.Snapshot.Storage.path(
            testFilePath: "/path/to/MyTests.swift",
            function: "testExample()",
            name: "my-snapshot",
            counter: 0,
            pathExtension: "json"
        )
        let pathString = Swift.String(path)
        #expect(pathString == Swift.String(File.Path("/path/to/.snapshots/my-snapshot.json")))
    }

    @Test
    func `path uses custom snapshot directory when provided`() {
        let customDir = File.Path("/custom/snapshots")
        let path = Test::Test.Snapshot.Storage.path(
            testFilePath: "/path/to/MyTests.swift",
            function: "testExample()",
            name: "my-snapshot",
            counter: 0,
            pathExtension: "json",
            directory: customDir
        )
        #expect(Swift.String(path) == Swift.String(File.Path("/custom/snapshots/my-snapshot.json")))
    }

    @Test
    func `path uses subdirectory when provided`() throws {
        let sub = File.Path.Component(unchecked: "PDF.Test.Snapshot")
        let path = Test::Test.Snapshot.Storage.path(
            testFilePath: "/path/to/Tests.swift",
            function: "testExample()",
            name: "my-snapshot",
            counter: 0,
            pathExtension: "pdf",
            subdirectory: sub
        )
        let pathString = Swift.String(path)
        #expect(
            pathString
                == Swift.String(File.Path("/path/to/.snapshots/PDF.Test.Snapshot/my-snapshot.pdf"))
        )
    }

    @Test
    func `unnamed path uses function and counter`() {
        let path = Test::Test.Snapshot.Storage.path(
            testFilePath: "/path/to/Tests.swift",
            function: "testFoo(bar:)",
            name: nil,
            counter: 3,
            pathExtension: "txt"
        )
        let pathString = Swift.String(path)
        #expect(pathString == Swift.String(File.Path("/path/to/.snapshots/testFoo.3.txt")))
    }

    @Test
    func `named path uses name directly without function prefix`() {
        let path = Test::Test.Snapshot.Storage.path(
            testFilePath: "/path/to/Tests.swift",
            function: "testExample()",
            name: "user-profile",
            counter: 1,
            pathExtension: "json"
        )
        let pathString = Swift.String(path)
        #expect(pathString == Swift.String(File.Path("/path/to/.snapshots/user-profile.json")))
    }
}

// MARK: - EdgeCase

extension Test::Test.Snapshot.Storage.`Storage Tests`.`Edge Case` {
    @Test
    func `subdirectory combined with custom snapshot directory`() throws {
        let sub = File.Path.Component(unchecked: "MyType")
        let path = Test::Test.Snapshot.Storage.path(
            testFilePath: "/path/to/Tests.swift",
            function: "testExample()",
            name: "output",
            counter: 0,
            pathExtension: "txt",
            directory: File.Path("/custom"),
            subdirectory: sub
        )
        #expect(Swift.String(path) == Swift.String(File.Path("/custom/MyType/output.txt")))
    }
}
