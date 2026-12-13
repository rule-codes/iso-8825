#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_8825
    import Testing

    extension Allocations {
        static let boolean: [UInt8] = [0x01, 0x01, 0xFF]

        // CEILING: The parser keeps the nodes it reads in one array, which the node it returns refers to.
        @Test
        func `ISO.8825.BER.parse(_:) makes the node list`() {
            Self.record("ISO.`8825`.BER.parse(_:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8825`.BER.parse(Self.boolean))
                } catch {}
            }
        }

        // CEILING: The parser keeps the nodes it reads in one array, which the node it returns refers to.
        @Test
        func `ISO.8825.DER.parse(_:) makes the node list`() {
            Self.record("ISO.`8825`.DER.parse(_:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8825`.DER.parse(Self.boolean))
                } catch {}
            }
        }

        // CEILING: Parsing the bytes makes the parser's node list.
        @Test
        func `ISO.8825.BER.ImplicitlyTaggable.init(berEncoded:withIdentifier:) parses once`() {
            Self.record("ISO.`8825`.BER.ImplicitlyTaggable.init(berEncoded:withIdentifier:)", expected: 1) {
                do {
                    Benchmark.consume(try Bool(berEncoded: Self.boolean))
                } catch {}
            }
        }

        // CEILING: Parsing the bytes makes the parser's node list.
        @Test
        func `ISO.8825.DER.ImplicitlyTaggable.init(derEncoded:withIdentifier:) parses once`() {
            Self.record("ISO.`8825`.DER.ImplicitlyTaggable.init(derEncoded:withIdentifier:)", expected: 1) {
                do {
                    Benchmark.consume(try Bool(derEncoded: Self.boolean))
                } catch {}
            }
        }

        // CEILING: The value keeps its DER bytes in one array.
        @Test
        func `ISO.8825.Any.init(erasing:) keeps the encoding`() {
            Self.record("ISO.`8825`.`Any`.init(erasing:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8825`.`Any`(erasing: true))
                } catch {}
            }
        }
    }
#endif
