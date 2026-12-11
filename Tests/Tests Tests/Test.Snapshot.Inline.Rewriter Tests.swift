#if SwiftSyntax
    import Testing

    @testable import Tests_Inline_Snapshot

    extension Test::Test.Snapshot.Inline.Rewriter {
        @Suite
        struct `Rewriter Tests` {
            @Suite struct Unit {}
        }
    }

    extension Test::Test.Snapshot.Inline.Rewriter.`Rewriter Tests`.Unit {

        @Test
        func `plain Text`() {
            #expect(hashCount(for: "Hello, world!") == 0)
        }

        @Test
        func `empty String`() {
            #expect(hashCount(for: "") == 0)
        }

        @Test
        func `single Quote`() {
            #expect(hashCount(for: #"She said "hi""#) == 0)
        }

        @Test
        func `two Consecutive Quotes`() {
            #expect(hashCount(for: #"value=""#) == 0)
        }
    }

    extension Test::Test.Snapshot.Inline.Rewriter.`Rewriter Tests`.Unit {

        @Test
        func `triple Quotes Need One Hash`() {
            #expect(hashCount(for: #"content with """ in it"#) == 1)
        }

        @Test
        func `triple Quotes Followed By One Hash`() {
            #expect(hashCount(for: ##"content with """# in it"##) == 2)
        }

        @Test
        func `triple Quotes Followed By Two Hashes`() {
            #expect(hashCount(for: ###"content with """## in it"###) == 3)
        }
    }

    extension Test::Test.Snapshot.Inline.Rewriter.`Rewriter Tests`.Unit {

        @Test
        func `backslash Needs One Hash`() {
            #expect(hashCount(for: #"path\to\file"#) == 1)
        }

        @Test
        func `backslash Paren Needs One Hash`() {
            #expect(hashCount(for: #"value is \(x)"#) == 1)
        }
    }

    extension Test::Test.Snapshot.Inline.Rewriter.`Rewriter Tests`.Unit {

        @Test
        func `backslash Hash Paren Needs Two Hashes`() {
            #expect(hashCount(for: ##"value is \#(x)"##) == 2)
        }

        @Test
        func `backslash Double Hash Paren Needs Three Hashes`() {
            #expect(hashCount(for: ###"value is \##(x)"###) == 3)
        }

        @Test
        func `backslash Hash Alone Needs Two Hashes`() {
            #expect(hashCount(for: ##"contains \# sequence"##) == 2)
        }

        @Test
        func `backslash Hash N Newline Needs Two Hashes`() {
            #expect(hashCount(for: ##"contains \#n newline"##) == 2)
        }

        @Test
        func `backslash Double Hash N Newline Needs Three Hashes`() {
            #expect(hashCount(for: ###"contains \##n newline"###) == 3)
        }
    }

    extension Test::Test.Snapshot.Inline.Rewriter.`Rewriter Tests`.Unit {

        @Test
        func `triple Quote And Backslash Hash Take Maximum`() {
            let content = ##"has """ and \#(x)"##
            #expect(hashCount(for: content) == 2)
        }

        @Test
        func `triple Quote Hash And Backslash Take Maximum`() {
            let content = ##"has """# and \"##
            #expect(hashCount(for: content) == 2)
        }
    }
#endif
