#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_8824
    import ISO_8825
    import Testing

    extension Allocations {
        static let boolean: [UInt8] = [0x01, 0x01, 0xFF]
        static let commonName: ISO.`8824`.`1`.ObjectIdentifier = [2, 5, 4, 3]

        // CEILING: The serializer keeps the bytes it writes in one array.
        @Test
        func `ISO.8824.1.ObjectIdentifier.serialize(into:withIdentifier:) holds its bytes`() {
            Self.record("ISO.`8824`.`1`.ObjectIdentifier.serialize(into:withIdentifier:)", expected: 1) {
                var serializer = ISO.`8825`.`1`.DER.Serializer()
                do {
                    try Self.commonName.serialize(into: &serializer, withIdentifier: .objectIdentifier)
                } catch {}
                Benchmark.consume(serializer)
            }
        }

        // CEILING: The parser keeps the nodes it reads in one array, which the node it returns refers to.
        @Test
        func `ISO.8825.1.BER.parse(_:) makes the node list`() {
            Self.record("ISO.`8825`.`1`.BER.parse(_:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8825`.`1`.BER.parse(Self.boolean))
                } catch {}
            }
        }

        // CEILING: The parser keeps the nodes it reads in one array, which the node it returns refers to.
        @Test
        func `ISO.8825.1.DER.parse(_:) makes the node list`() {
            Self.record("ISO.`8825`.`1`.DER.parse(_:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8825`.`1`.DER.parse(Self.boolean))
                } catch {}
            }
        }

        // CEILING: Parsing the bytes makes the parser's node list.
        @Test
        func `ISO.8825.1.BER.ImplicitlyTaggable.init(berEncoded:withIdentifier:) parses once`() {
            Self.record("ISO.`8825`.`1`.BER.ImplicitlyTaggable.init(berEncoded:withIdentifier:)", expected: 1) {
                do {
                    Benchmark.consume(try Bool(berEncoded: Self.boolean))
                } catch {}
            }
        }

        // CEILING: Parsing the bytes makes the parser's node list.
        @Test
        func `ISO.8825.1.DER.ImplicitlyTaggable.init(derEncoded:withIdentifier:) parses once`() {
            Self.record("ISO.`8825`.`1`.DER.ImplicitlyTaggable.init(derEncoded:withIdentifier:)", expected: 1) {
                do {
                    Benchmark.consume(try Bool(derEncoded: Self.boolean))
                } catch {}
            }
        }

        // CEILING: The value keeps its DER bytes in one array.
        @Test
        func `ISO.8825.1.Any.init(erasing:) keeps the encoding`() {
            Self.record("ISO.`8825`.`1`.`Any`.init(erasing:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8825`.`1`.`Any`(erasing: true))
                } catch {}
            }
        }

        // CEILING: The value keeps its DER bytes in one array.
        @Test
        func `ISO.8825.1.Any.init(erasing:withIdentifier:) keeps the encoding`() {
            Self.record("ISO.`8825`.`1`.`Any`.init(erasing:withIdentifier:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8825`.`1`.`Any`(erasing: true, withIdentifier: .boolean))
                } catch {}
            }
        }

        // CEILING: The serializer keeps the bytes it writes in one array.
        @Test
        func `ISO.8825.1.DER.Serializer.serialize(_:explicitlyTaggedWithIdentifier:) holds its bytes`() {
            Self.record("ISO.`8825`.`1`.DER.Serializer.serialize(_:explicitlyTaggedWithIdentifier:)", expected: 1) {
                var serializer = ISO.`8825`.`1`.DER.Serializer()
                do {
                    try serializer.serialize(true, explicitlyTaggedWithIdentifier: .sequence)
                } catch {}
                Benchmark.consume(serializer)
            }
        }

        // CEILING: The serializer keeps the bytes it writes in one array.
        @Test
        func `ISO.8825.1.DER.Serializer.serialize(_:explicitlyTaggedWithTagNumber:tagClass:) holds its bytes`() {
            Self.record("ISO.`8825`.`1`.DER.Serializer.serialize(_:explicitlyTaggedWithTagNumber:tagClass:)", expected: 1) {
                var serializer = ISO.`8825`.`1`.DER.Serializer()
                do {
                    try serializer.serialize(true, explicitlyTaggedWithTagNumber: 0, tagClass: .contextSpecific)
                } catch {}
                Benchmark.consume(serializer)
            }
        }
    }
#endif
