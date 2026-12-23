import ISO_8824
import ISO_8825
import Testing

@Suite
struct `ISO.8825.1.Failure Tests` {
    typealias DER = ISO.`8825`.`1`.DER
    typealias BER = ISO.`8825`.`1`.BER

    enum Outcome: Hashable {
        case none
        case encoding(ISO.`8824`.`1`.Error.Code)
        case excess(Int)
    }

    static func outcome<Value>(_ body: () throws(Percentage.Failure) -> Value) -> Outcome {
        do throws(Percentage.Failure) {
            _ = try body()
            return .none
        } catch {
            switch error {
            case .encoding(let error): return .encoding(error.code)
            case .excess(let value): return .excess(value)
            }
        }
    }

    static func node(_ bytes: [UInt8]) throws(Percentage.Failure) -> ISO.`8825`.`1`.Node {
        try Percentage.Failure.encoding { () throws(ISO.`8824`.`1`.Error) in try DER.parse(bytes) }
    }

    static func nodes(_ bytes: [UInt8]) throws(Percentage.Failure) -> ISO.`8825`.`1`.Node.Collection.Iterator {
        let node = try node([0x30, UInt8(bytes.count)] + bytes)
        guard case .constructed(let nodes) = node.content else { throw .encoding(.unexpectedFieldType(node.identifier)) }
        return nodes.makeIterator()
    }

    static let fifty: [UInt8] = [0x02, 0x01, 0x32]
    static let excess: [UInt8] = [0x02, 0x01, 0x65]
    static let boolean: [UInt8] = [0x01, 0x01, 0xFF]
    static let cases: [([UInt8], Outcome)] = [(fifty, .none), (excess, .excess(101)), (boolean, .encoding(.unexpectedFieldType))]

    static func wrapped(_ tag: UInt8, _ bytes: [UInt8]) -> [UInt8] { [tag, UInt8(bytes.count)] + bytes }

    @Test(arguments: cases)
    func `a type reads itself with its own error`(bytes: [UInt8], expected: Outcome) {
        #expect(Self.outcome { () throws(Percentage.Failure) in try Percentage(derEncoded: bytes) } == expected)
        #expect(Self.outcome { () throws(Percentage.Failure) in try Percentage(berEncoded: bytes) } == expected)
        #expect(Self.outcome { () throws(Percentage.Failure) in try Percentage(derEncoded: bytes[...]) } == expected)
        #expect(Self.outcome { () throws(Percentage.Failure) in try Percentage(berEncoded: bytes[...]) } == expected)
    }

    @Test
    func `bytes that are no encoding reach the caller as the error of the encoding`() {
        #expect(Self.outcome { () throws(Percentage.Failure) in try Percentage(derEncoded: [0x02, 0x05]) } == .encoding(.truncatedASN1Field))
        #expect(Self.outcome { () throws(Percentage.Failure) in try Percentage(berEncoded: [0x02, 0x05]) } == .encoding(.truncatedASN1Field))
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes([])
                return try Percentage(derEncoded: &nodes)
            } == .encoding(.invalidASN1Object)
        )
    }

    @Test(arguments: cases)
    func `SEQUENCE and SET pass the error of their builder on`(bytes: [UInt8], expected: Outcome) {
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                try DER.sequence(Self.node(Self.wrapped(0x30, bytes)), identifier: .sequence) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(Percentage.Failure) in
                    try Percentage(derEncoded: &nodes)
                }
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                try BER.sequence(Self.node(Self.wrapped(0x30, bytes)), identifier: .sequence) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(Percentage.Failure) in
                    try Percentage(berEncoded: &nodes)
                }
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                try DER.set(Self.node(Self.wrapped(0x31, bytes)), identifier: .set) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(Percentage.Failure) in
                    try Percentage(derEncoded: &nodes)
                }
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                try BER.set(Self.node(Self.wrapped(0x31, bytes)), identifier: .set) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(Percentage.Failure) in
                    try Percentage(berEncoded: &nodes)
                }
            } == expected
        )
    }

    @Test
    func `SEQUENCE and SET give their own refusal as the error of the encoding`() {
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                try DER.sequence(Self.node(Self.fifty), identifier: .sequence) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(Percentage.Failure) in
                    try Percentage(derEncoded: &nodes)
                }
            } == .encoding(.unexpectedFieldType)
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                try DER.set(Self.node(Self.wrapped(0x31, Self.fifty + Self.fifty)), identifier: .set) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(Percentage.Failure) in
                    try Percentage(derEncoded: &nodes)
                }
            } == .encoding(.invalidASN1Object)
        )
    }

    @Test(arguments: cases)
    func `SEQUENCE OF and SET OF pass the error of their element on`(bytes: [UInt8], expected: Outcome) {
        let sequence = Self.wrapped(0x30, bytes)
        let set = Self.wrapped(0x31, bytes)
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                try DER.sequence(of: Percentage.self, identifier: .sequence, rootNode: Self.node(sequence))
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(sequence)
                return try BER.sequence(of: Percentage.self, identifier: .sequence, nodes: &nodes)
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                try DER.set(of: Percentage.self, identifier: .set, rootNode: Self.node(set))
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(set)
                return try BER.set(of: Percentage.self, identifier: .set, nodes: &nodes)
            } == expected
        )
    }

    @Test
    func `each member of a lazy set holds its own error`() throws {
        let bytes = Self.wrapped(0x31, Self.boolean + Self.fifty + Self.excess)
        let expected: [Outcome] = [.encoding(.unexpectedFieldType), .none, .excess(101)]
        let distinguished = try DER.lazySet(of: Percentage.self, identifier: .set, rootNode: DER.parse(bytes))
        #expect(distinguished.map { member in Self.outcome { () throws(Percentage.Failure) in try member.get() } } == expected)
        let basic = try BER.lazySet(of: Percentage.self, identifier: .set, rootNode: BER.parse(bytes))
        #expect(basic.map { member in Self.outcome { () throws(Percentage.Failure) in try member.get() } } == expected)
    }

    @Test(arguments: cases)
    func `tagged values pass the error on`(bytes: [UInt8], expected: Outcome) {
        let field = Self.wrapped(0xA0, bytes)
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(field)
                return try DER.optionalExplicitlyTagged(&nodes, tagNumber: 0, tagClass: .contextSpecific) { node throws(Percentage.Failure) in
                    try Percentage(derEncoded: node)
                }
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(field)
                return try BER.optionalExplicitlyTagged(&nodes, tagNumber: 0, tagClass: .contextSpecific) { node throws(Percentage.Failure) in
                    try Percentage(berEncoded: node)
                }
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(field)
                return try DER.explicitlyTagged(&nodes, tagNumber: 0, tagClass: .contextSpecific) { node throws(Percentage.Failure) in
                    try Percentage(derEncoded: node)
                }
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                try BER.explicitlyTagged(Self.node(field), tagNumber: 0, tagClass: .contextSpecific) { node throws(Percentage.Failure) in
                    try Percentage(berEncoded: node)
                }
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(field)
                return try DER.decodeDefaultExplicitlyTagged(&nodes, tagNumber: 0, tagClass: .contextSpecific, defaultValue: Percentage(1))
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(field)
                return try BER.decodeDefaultExplicitlyTagged(&nodes, tagNumber: 0, tagClass: .contextSpecific, defaultValue: Percentage(1))
            } == expected
        )
    }

    @Test(arguments: [(fifty, Outcome.none), (excess, .excess(101)), ([0x02, 0x00], .encoding(.invalidASN1IntegerEncoding))])
    func `optional and default values pass the error on`(bytes: [UInt8], expected: Outcome) {
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(bytes)
                return try DER.optionalImplicitlyTagged(&nodes) as Percentage?
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(bytes)
                return try BER.optionalImplicitlyTagged(&nodes) as Percentage?
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(bytes)
                return try DER.decodeDefault(&nodes, defaultValue: Percentage(1))
            } == expected
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(bytes)
                return try BER.decodeDefault(&nodes, defaultValue: Percentage(1))
            } == expected
        )
    }

    @Test
    func `a DEFAULT that is written out is an error of the encoding`() {
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var nodes = try Self.nodes(Self.fifty)
                return try DER.decodeDefault(&nodes, defaultValue: Percentage(50))
            } == .encoding(.invalidASN1Object)
        )
    }

    @Test
    func `ISO.8825.1.Any passes the error on when it is made and when it is read`() throws {
        #expect(Self.outcome { () throws(Percentage.Failure) in try ISO.`8825`.`1`.`Any`(erasing: Percentage(101)) } == .excess(101))
        let any = try ISO.`8825`.`1`.`Any`(erasing: 101)
        #expect(Self.outcome { () throws(Percentage.Failure) in try Percentage(asn1Any: any) } == .excess(101))
        #expect(Self.outcome { () throws(Percentage.Failure) in try Percentage(berASN1Any: any) } == .excess(101))
    }

    enum Write: CaseIterable {
        case plain, constructed, tagged, taggedBlock, optional, optionalTagged, sequenceOf, setOf

        func callAsFunction(_ value: Percentage, into coder: inout DER.Serializer) throws(Percentage.Failure) {
            switch self {
            case .plain:
                try coder.serialize(value)

            case .constructed:
                try coder.appendConstructedNode(identifier: .sequence) { (coder: inout DER.Serializer) throws(Percentage.Failure) in
                    try coder.serialize(value)
                }

            case .tagged:
                try coder.serialize(value, explicitlyTaggedWithTagNumber: 0, tagClass: .contextSpecific)

            case .taggedBlock:
                try coder.serialize(explicitlyTaggedWithTagNumber: 0, tagClass: .contextSpecific) { (coder: inout DER.Serializer) throws(Percentage.Failure) in
                    try coder.serialize(value)
                }

            case .optional:
                try coder.serializeOptionalImplicitlyTagged(value)

            case .optionalTagged:
                try coder.serializeOptionalImplicitlyTagged(value, withIdentifier: .integer)

            case .sequenceOf:
                try coder.serializeSequenceOf([value])

            case .setOf:
                try coder.serializeSetOf([value])
            }
        }
    }

    @Test(arguments: Write.allCases)
    func `each way to write a value passes its error on`(write: Write) {
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var coder = DER.Serializer()
                try write(Percentage(50), into: &coder)
            } == .none
        )
        #expect(
            Self.outcome { () throws(Percentage.Failure) in
                var coder = DER.Serializer()
                try write(Percentage(101), into: &coder)
            } == .excess(101)
        )
    }
}
