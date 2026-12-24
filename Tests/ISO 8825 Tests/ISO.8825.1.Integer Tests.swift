import ISO_8824
import Testing

@testable import ISO_8825

enum `ISO.8825.1.Integer Tests` {}

extension `ISO.8825.1.Integer Tests` {
    @Suite
    struct Test {}
}

extension `ISO.8825.1.Integer Tests`.Test {
    @Test
    func `ArraySlice round-trips as INTEGER content bytes`() throws {

        let integerBytes: ArraySlice<UInt8> = [
            0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0A,
        ]

        var serializer = ISO.`8825`.`1`.DER.Serializer()
        try serializer.serialize(integerBytes)
        #expect(serializer.serializedBytes == [0x02, 0x0A] + integerBytes)

        let parsed = try ISO.`8825`.`1`.DER.parse(serializer.serializedBytes)
        let roundTripped = try ArraySlice<UInt8>(derEncoded: parsed)
        #expect(roundTripped == integerBytes)
    }

    @Test
    func `ArraySlice INTEGER gains a leading zero octet when the top bit is set`() throws {

        let integerBytes: ArraySlice<UInt8> = [
            0xFF, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0A,
        ]

        var serializer = ISO.`8825`.`1`.DER.Serializer()
        try serializer.serialize(integerBytes)
        #expect(serializer.serializedBytes == [0x02, 0x0B, 0x00] + integerBytes)

        let parsed = try ISO.`8825`.`1`.DER.parse(serializer.serializedBytes)
        let roundTripped = try ArraySlice<UInt8>(derEncoded: parsed)
        #expect(roundTripped == integerBytes)
    }

    @Test
    func `leading octets that repeat the sign are left out of an INTEGER of bytes`() throws {
        for (bytes, content) in [
            ([], [0]), ([0], [0]), ([0, 0, 5], [5]), ([0, 0, 0x80], [0, 0x80]), ([0, 5, 0], [5, 0]),
        ] as [(ArraySlice<UInt8>, [UInt8])] {
            var serializer = ISO.`8825`.`1`.DER.Serializer()
            try serializer.serialize(bytes)
            #expect(serializer.serializedBytes == [0x02, UInt8(content.count)] + content)
        }
    }

    @Test(
        arguments: [
            (0, [0x00]), (1, [0x01]), (127, [0x7F]), (128, [0x00, 0x80]), (255, [0x00, 0xFF]), (256, [0x01, 0x00]),
            (32767, [0x7F, 0xFF]), (32768, [0x00, 0x80, 0x00]), (65535, [0x00, 0xFF, 0xFF]),
            (-1, [0xFF]), (-128, [0x80]), (-129, [0xFF, 0x7F]), (-256, [0xFF, 0x00]),
            (-32768, [0x80, 0x00]), (-32769, [0xFF, 0x7F, 0xFF]),
        ] as [(Int, [UInt8])]
    )
    func `Int is written in the fewest octets that keep its sign`(value: Int, content: [UInt8]) throws {
        var serializer = ISO.`8825`.`1`.DER.Serializer()
        try serializer.serialize(value)
        #expect(serializer.serializedBytes == [0x02, UInt8(content.count)] + content)
        #expect(try Int(derEncoded: serializer.serializedBytes) == value)
        #expect(try Int(berEncoded: serializer.serializedBytes) == value)
    }

    @Test
    func `every fixed-width type round-trips its limits and its octet boundaries`() throws {
        try Self.roundTripBoundaries(of: Int8.self)
        try Self.roundTripBoundaries(of: UInt8.self)
        try Self.roundTripBoundaries(of: Int16.self)
        try Self.roundTripBoundaries(of: UInt16.self)
        try Self.roundTripBoundaries(of: Int32.self)
        try Self.roundTripBoundaries(of: UInt32.self)
        try Self.roundTripBoundaries(of: Int64.self)
        try Self.roundTripBoundaries(of: UInt64.self)
        try Self.roundTripBoundaries(of: Int.self)
        try Self.roundTripBoundaries(of: UInt.self)
    }

    static func roundTripBoundaries<T: FixedWidthInteger & ISO.`8825`.`1`.Integer.Representable>(of type: T.Type) throws {
        var values: Set<T> = [.min, .min + 1, 0, 1, .max - 1, .max]
        for bits in stride(from: 7, to: T.bitWidth, by: 1) where bits % 8 == 7 || bits % 8 == 0 {
            let power: T = 1 << bits
            for value in [power &- 1, power, power &+ 1] {
                values.formUnion([value, 0 &- value])
            }
        }
        for value in values {
            var serializer = ISO.`8825`.`1`.DER.Serializer()
            try serializer.serialize(value)
            #expect(try T(derEncoded: serializer.serializedBytes) == value)
            #expect(try T(berEncoded: serializer.serializedBytes) == value)
        }
    }
}
