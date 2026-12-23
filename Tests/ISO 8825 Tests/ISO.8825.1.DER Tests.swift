import ISO_8824
import ISO_8825
import Testing

@Suite
struct `ISO.8825.1.DER Tests` {
    typealias DER = ISO.`8825`.`1`.DER

    static func nodes(_ content: [UInt8]) throws -> ISO.`8825`.`1`.Node.Collection.Iterator {
        let node = try DER.parse([0x30, UInt8(content.count)] + content)
        guard case .constructed(let nodes) = node.content else { throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier) }
        return nodes.makeIterator()
    }

    static func bytes(_ write: (inout DER.Serializer) throws(ISO.`8824`.`1`.Error) -> Void) throws(ISO.`8824`.`1`.Error) -> [UInt8] {
        var serializer = DER.Serializer()
        try write(&serializer)
        return serializer.serializedBytes
    }

    @Test
    func `false and true are the bytes 0x00 and 0xff`() throws {
        #expect(try Self.bytes { coder throws(ISO.`8824`.`1`.Error) in try coder.serialize(false) } == [0x01, 0x01, 0x00])
        #expect(try Self.bytes { coder throws(ISO.`8824`.`1`.Error) in try coder.serialize(true) } == [0x01, 0x01, 0xFF])
    }

    @Test
    func `an IA5String is written with its tag`() throws {
        let string = ISO.`8824`.`1`.IA5String("a@b")
        #expect(try Self.bytes { coder throws(ISO.`8824`.`1`.Error) in try coder.serialize(string) } == [0x16, 0x03, 0x61, 0x40, 0x62])
    }

    @Test(arguments: [("500101000000Z", 1950), ("991231235959Z", 1999), ("000101000000Z", 2000), ("491231235959Z", 2049)])
    func `the two digits of a UTCTime name a year from 1950 to 2049`(text: Swift.String, year: Int) throws {
        let encoded = [0x17, 0x0D] + Array(text.utf8)
        let time = try ISO.`8824`.`1`.UTCTime(derEncoded: ArraySlice(encoded))
        #expect(time.year == year)
        #expect(try Self.bytes { coder throws(ISO.`8824`.`1`.Error) in try coder.serialize(time) } == encoded)
    }

    @Test(arguments: ["9105062345Z", "910506234540", "910506234540ZZ", "91x506234540Z", "910506234540+0100"])
    func `a UTCTime without seconds, without Z or with more after it is refused`(text: Swift.String) {
        let encoded = [0x17, UInt8(text.utf8.count)] + Array(text.utf8)
        #expect(throws: ISO.`8824`.`1`.Error.self) { try ISO.`8824`.`1`.UTCTime(derEncoded: encoded) }
    }

    @Test
    func `SEQUENCE OF is written and read back in order`() throws {
        let encoded: [UInt8] = [0x30, 0x06, 0x02, 0x01, 0x02, 0x02, 0x01, 0x01]
        #expect(try Self.bytes { coder throws(ISO.`8824`.`1`.Error) in try coder.serializeSequenceOf([2, 1]) } == encoded)
        var nodes = try Self.nodes(encoded)
        #expect(try DER.sequence(of: Int.self, identifier: .sequence, nodes: &nodes) == [2, 1])
        #expect(throws: ISO.`8824`.`1`.Error.self) { try DER.sequence(of: Int.self, identifier: .sequence, nodes: &nodes) }
        #expect(throws: ISO.`8824`.`1`.Error.self) { try DER.sequence(of: Int.self, identifier: .set, rootNode: DER.parse(encoded)) }
    }

    @Test
    func `SET OF reads from the next node`() throws {
        var nodes = try Self.nodes([0x31, 0x06, 0x02, 0x01, 0x01, 0x02, 0x01, 0x02])
        #expect(try DER.set(of: Int.self, identifier: .set, nodes: &nodes) == [1, 2])
        #expect(throws: ISO.`8824`.`1`.Error.self) { try DER.set(of: Int.self, identifier: .set, nodes: &nodes) }
    }

    @Test
    func `a DEFAULT is used when the field is absent and refused when it is written out`() throws {
        let fields: [UInt8] = [0x02, 0x01, 0x07]
        var other = try Self.nodes(fields)
        #expect(try DER.decodeDefault(&other, defaultValue: true))
        #expect(try DER.decodeDefault(&other, defaultValue: 1) == 7)
        #expect(try DER.decodeDefault(&other, identifier: .integer, defaultValue: 1) == 1)
        var written = try Self.nodes(fields)
        #expect(throws: ISO.`8824`.`1`.Error.self) { try DER.decodeDefault(&written, defaultValue: 7) }
    }

    @Test
    func `an explicitly tagged DEFAULT is used when the field is absent and refused when it is written out`() throws {
        let fields: [UInt8] = [0xA1, 0x03, 0x02, 0x01, 0x07]
        var nodes = try Self.nodes(fields)
        #expect(try DER.decodeDefaultExplicitlyTagged(&nodes, tagNumber: 2, tagClass: .contextSpecific, defaultValue: 5) == 5)
        #expect(try DER.decodeDefaultExplicitlyTagged(&nodes, tagNumber: 1, tagClass: .contextSpecific, defaultValue: 5) == 7)
        var written = try Self.nodes(fields)
        #expect(throws: ISO.`8824`.`1`.Error.self) {
            try DER.decodeDefaultExplicitlyTagged(&written, tagNumber: 1, tagClass: .contextSpecific, defaultValue: 7)
        }
    }

    @Test
    func `an optional value is written when present and leaves nothing when absent`() throws {
        #expect(try Self.bytes { coder throws(ISO.`8824`.`1`.Error) in try coder.serializeOptionalImplicitlyTagged(7) } == [0x02, 0x01, 0x07])
        #expect(try Self.bytes { coder throws(ISO.`8824`.`1`.Error) in try coder.serializeOptionalImplicitlyTagged(Int?.none) } == [])
    }

    @Test
    func `a value reads from a slice under another tag`() throws {
        let encoded: [UInt8] = [0xFF, 0x81, 0x01, 0x07]
        let tag = ISO.`8824`.`1`.Identifier(tagWithNumber: 1, tagClass: .contextSpecific)
        #expect(try Int(derEncoded: encoded.dropFirst(), withIdentifier: tag) == 7)
    }
}
