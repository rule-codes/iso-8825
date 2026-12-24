import ISO_8824
import ISO_8825
import Testing

@Suite
struct `ISO.8825.1.BER Tests` {
    typealias BER = ISO.`8825`.`1`.BER
    typealias OctetString = ISO.`8824`.`1`.OctetString

    static let split: [UInt8] = [0x24, 0x06, 0x04, 0x01, 0x41, 0x04, 0x01, 0x42]
    static let whole = OctetString(contentBytes: [0x41, 0x42])

    static func nodes(_ content: [UInt8]) throws -> ISO.`8825`.`1`.Node.Collection.Iterator {
        let node = try BER.parse([0x30, UInt8(content.count)] + content)
        guard case .constructed(let nodes) = node.content else { throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier) }
        return nodes.makeIterator()
    }

    @Test
    func `a value of indefinite length without its end marker is refused`() {
        #expect(throws: ISO.`8824`.`1`.Error.truncatedASN1Field()) { try BER.parse([0x30, 0x80, 0x05, 0x00]) }
        #expect(throws: ISO.`8824`.`1`.Error.truncatedASN1Field()) { try BER.parse([0x30, 0x80]) }
    }

    @Test
    func `an end marker cut off after its first octet is a truncated field`() {
        #expect(throws: ISO.`8824`.`1`.Error.truncatedASN1Field()) { try BER.parse([0x30, 0x80, 0x05, 0x00, 0x00]) }
    }

    @Test(
        arguments: [
            [0x00, 0x00],
            [0x30, 0x02, 0x00, 0x00],
            [0x30, 0x80, 0x30, 0x02, 0x00, 0x00, 0x00, 0x00],
            [0x30, 0x80, 0x30, 0x02, 0x00, 0x00, 0x05, 0x00, 0x00, 0x00],
            [0x30, 0x80, 0x00, 0x01, 0x41, 0x00, 0x00],
            [0x30, 0x80, 0x00, 0x81, 0x00, 0x00, 0x00],
            [0x30, 0x80, 0x20, 0x00, 0x00, 0x00],
            [0x30, 0x80, 0x20, 0x80, 0x00, 0x00, 0x00, 0x00],
        ] as [[UInt8]]
    )
    func `universal tag 0 is refused except as the end of an indefinite length`(bytes: [UInt8]) {
        let error = #expect(throws: ISO.`8824`.`1`.Error.self) { try BER.parse(bytes) }
        #expect(error?.code == .invalidASN1Object)
    }

    @Test(arguments: [[0x00, 0x00], [0x30, 0x02, 0x00, 0x00], [0x30, 0x02, 0x20, 0x00]] as [[UInt8]])
    func `DER refuses universal tag 0`(bytes: [UInt8]) {
        let error = #expect(throws: ISO.`8824`.`1`.Error.self) { try ISO.`8825`.`1`.DER.parse(bytes) }
        #expect(error?.code == .invalidASN1Object)
    }

    @Test
    func `tag 0 of another class is read`() throws {
        #expect(try BER.parse([0x80, 0x00]).encodedBytes == [0x80, 0x00])
        #expect(try ISO.`8825`.`1`.DER.parse([0xA0, 0x00]).encodedBytes == [0xA0, 0x00])
    }

    @Test
    func `each indefinite length ends at its own level`() throws {
        let inner: [UInt8] = [0x31, 0x80, 0x30, 0x80, 0x05, 0x00, 0x00, 0x00, 0x00, 0x00]
        let last: [UInt8] = [0x02, 0x01, 0x07]
        let bytes = [0x30, 0x80] + inner + last + [0x00, 0x00]
        let node = try BER.parse(bytes)
        guard case .constructed(let nodes) = node.content else { throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier) }
        #expect(nodes.map { Array($0.encodedBytes) } == [inner, last])
        #expect(node.encodedBytes.elementsEqual(bytes))
        #expect(throws: ISO.`8824`.`1`.Error.truncatedASN1Field()) { try BER.parse(bytes.dropLast(2)) }
        #expect(throws: ISO.`8824`.`1`.Error.self) { try BER.parse(bytes + [0x00, 0x00]) }
    }

    @Test
    func `values of indefinite length nest`() throws {
        let bytes: [UInt8] = [0x30, 0x80, 0x30, 0x80, 0x00, 0x00, 0x05, 0x00, 0x00, 0x00]
        let node = try BER.parse(bytes)
        guard case .constructed(let nodes) = node.content else { throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier) }
        #expect(nodes.map { Array($0.encodedBytes) } == [[0x30, 0x80, 0x00, 0x00], [0x05, 0x00]])
    }

    @Test
    func `a value reads from an array, a slice and the next node by BER rules`() throws {
        #expect(try OctetString(berEncoded: Self.split) == Self.whole)
        #expect(try OctetString(berEncoded: ArraySlice(Self.split)) == Self.whole)
        #expect(throws: ISO.`8824`.`1`.Error.self) { try OctetString(derEncoded: Self.split) }
        var nodes = try Self.nodes([])
        #expect(throws: ISO.`8824`.`1`.Error.self) { try OctetString(berEncoded: &nodes) }
    }

    @Test
    func `a type that is only parseable reads from an array, a slice and the next node`() throws {
        let null: [UInt8] = [0x05, 0x00]
        let expected = try ISO.`8825`.`1`.`Any`(erasing: ISO.`8824`.`1`.Null())
        #expect(try ISO.`8825`.`1`.`Any`(berEncoded: null) == expected)
        #expect(try ISO.`8825`.`1`.`Any`(berEncoded: ArraySlice(null)) == expected)
        var nodes = try Self.nodes(null)
        #expect(try ISO.`8825`.`1`.`Any`(berEncoded: &nodes) == expected)
        #expect(throws: ISO.`8824`.`1`.Error.self) { try ISO.`8825`.`1`.`Any`(berEncoded: &nodes) }
    }

    @Test
    func `a type without BER rules of its own reads by its DER rules`() throws {
        #expect(try Version(berEncoded: [0x02, 0x01, 0x03]) == .third)
        #expect(throws: ISO.`8824`.`1`.Error.self) { try Version(berEncoded: [0x02, 0x02, 0x00, 0x03]) }
    }

    @Test
    func `integer bytes are taken as they are`() throws {
        #expect(try ArraySlice<UInt8>(berEncoded: [0x02, 0x02, 0x01, 0x02]) == [0x01, 0x02])
    }

    @Test
    func `SEQUENCE OF reads each element by BER rules`() throws {
        var nodes = try Self.nodes([0x30, 0x08] + Self.split)
        #expect(try BER.sequence(of: OctetString.self, identifier: .sequence, nodes: &nodes) == [Self.whole])
        #expect(throws: ISO.`8824`.`1`.Error.self) { try BER.sequence(of: OctetString.self, identifier: .sequence, nodes: &nodes) }
        #expect(throws: ISO.`8824`.`1`.Error.self) {
            try BER.sequence(of: OctetString.self, identifier: .set, rootNode: BER.parse([0x30, 0x00]))
        }
    }

    @Test
    func `SET OF takes elements in any order, where DER refuses them`() throws {
        let unsorted: [UInt8] = [0x31, 0x06, 0x02, 0x01, 0x02, 0x02, 0x01, 0x01]
        var nodes = try Self.nodes(unsorted)
        #expect(try BER.set(of: Int.self, identifier: .set, nodes: &nodes) == [2, 1])
        #expect(throws: ISO.`8824`.`1`.Error.self) { try BER.set(of: Int.self, identifier: .set, nodes: &nodes) }
        #expect(throws: ISO.`8824`.`1`.Error.self) {
            try ISO.`8825`.`1`.DER.set(of: Int.self, identifier: .set, rootNode: ISO.`8825`.`1`.DER.parse(unsorted))
        }
        #expect(throws: ISO.`8824`.`1`.Error.self) {
            try BER.lazySet(of: Int.self, identifier: .sequence, rootNode: BER.parse(unsorted))
        }
    }

    @Test
    func `a DEFAULT may be written out, and is used when the field is absent`() throws {
        let fields: [UInt8] = [0x02, 0x01, 0x07]
        var written = try Self.nodes(fields)
        #expect(try BER.decodeDefault(&written, defaultValue: 7) == 7)
        #expect(written.next() == nil)
        #expect(try BER.decodeDefault(&written, defaultValue: 7) == 7)
        var other = try Self.nodes(fields)
        #expect(try BER.decodeDefault(&other, defaultValue: true))
        #expect(try BER.decodeDefault(&other, identifier: .integer, defaultValue: 1) == 7)
    }

    @Test
    func `an explicitly tagged DEFAULT may be written out, and is used when the field is absent`() throws {
        var nodes = try Self.nodes([0xA1, 0x03, 0x02, 0x01, 0x07])
        #expect(try BER.decodeDefaultExplicitlyTagged(&nodes, tagNumber: 2, tagClass: .contextSpecific, defaultValue: 5) == 5)
        #expect(try BER.decodeDefaultExplicitlyTagged(&nodes, tagNumber: 1, tagClass: .contextSpecific, defaultValue: 7) == 7)
        #expect(nodes.next() == nil)
    }

    @Test
    func `an explicit tag on a node holds exactly one value`() throws {
        func integer(_ bytes: [UInt8]) throws -> Int {
            try BER.explicitlyTagged(BER.parse(bytes), tagNumber: 1, tagClass: .contextSpecific) {
                (node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) -> Int in try Int(berEncoded: node)
            }
        }
        #expect(try integer([0xA1, 0x03, 0x02, 0x01, 0x07]) == 7)
        #expect(throws: ISO.`8824`.`1`.Error.self) { try integer([0xA1, 0x00]) }
        #expect(throws: ISO.`8824`.`1`.Error.self) { try integer([0xA2, 0x03, 0x02, 0x01, 0x07]) }
    }

    @Test
    func `an implicit tag is handed to the builder when it is next`() throws {
        var nodes = try Self.nodes([0x81, 0x01, 0x07])
        let absent = BER.optionalImplicitlyTagged(&nodes, tagNumber: 2, tagClass: .contextSpecific) { $0.identifier }
        #expect(absent == nil)
        let present = BER.optionalImplicitlyTagged(&nodes, tagNumber: 1, tagClass: .contextSpecific) { $0.encodedBytes }
        #expect(present == [0x81, 0x01, 0x07])
    }

    @Test
    func `an erased value reads back by BER rules under its own and another tag`() throws {
        let erased = try ISO.`8825`.`1`.`Any`(berEncoded: BER.parse(Self.split))
        #expect(try OctetString(berASN1Any: erased) == Self.whole)
        let tag = ISO.`8824`.`1`.Identifier(tagWithNumber: 1, tagClass: .contextSpecific)
        let tagged = try ISO.`8825`.`1`.`Any`(erasing: Self.whole, withIdentifier: tag)
        #expect(try OctetString(berASN1Any: tagged, withIdentifier: tag) == Self.whole)
        #expect(try OctetString(asn1Any: tagged, withIdentifier: tag) == Self.whole)
    }

    @Test
    func `each string type joins the parts of a constructed string`() throws {
        func parts(_ tag: UInt8) -> [UInt8] { [tag | 0x20] + Self.split.dropFirst() }
        #expect(try ISO.`8824`.`1`.UTF8String(berEncoded: parts(12)) == ISO.`8824`.`1`.UTF8String("AB"))
        #expect(try ISO.`8824`.`1`.PrintableString(berEncoded: parts(19)) == ISO.`8824`.`1`.PrintableString("AB"))
        #expect(try ISO.`8824`.`1`.TeletexString(berEncoded: parts(20)) == ISO.`8824`.`1`.TeletexString(contentBytes: [0x41, 0x42]))
        #expect(try ISO.`8824`.`1`.IA5String(berEncoded: parts(22)) == ISO.`8824`.`1`.IA5String("AB"))
        #expect(try ISO.`8824`.`1`.VisibleString(berEncoded: parts(26)) == ISO.`8824`.`1`.VisibleString("AB"))
        #expect(try ISO.`8824`.`1`.UniversalString(berEncoded: parts(28)) == ISO.`8824`.`1`.UniversalString(contentBytes: [0x41, 0x42]))
        #expect(try ISO.`8824`.`1`.BMPString(berEncoded: parts(30)) == ISO.`8824`.`1`.BMPString(contentBytes: [0x41, 0x42]))
    }

    @Test
    func `each time type joins the parts of a constructed time`() throws {
        func parts(_ tag: UInt8, _ first: Swift.String, _ second: Swift.String) -> [UInt8] {
            let content = [0x04, UInt8(first.utf8.count)] + Array(first.utf8) + [0x04, UInt8(second.utf8.count)] + Array(second.utf8)
            return [tag | 0x20, UInt8(content.count)] + content
        }
        let utc = try ISO.`8824`.`1`.UTCTime(year: 1991, month: 5, day: 6, hours: 23, minutes: 45, seconds: 40)
        #expect(try ISO.`8824`.`1`.UTCTime(berEncoded: parts(23, "910506", "234540Z")) == utc)
        let general = try ISO.`8824`.`1`.GeneralizedTime(year: 1991, month: 5, day: 6, hours: 23, minutes: 45, seconds: 40, fractionalSeconds: 0)
        #expect(try ISO.`8824`.`1`.GeneralizedTime(berEncoded: parts(24, "19910506", "234540Z")) == general)
    }
}

private enum Version: ISO.`8825`.`1`.BER.Parseable {
    case third

    init(derEncoded node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) {
        guard try Int(derEncoded: node) == 3 else { throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier) }
        self = .third
    }
}
