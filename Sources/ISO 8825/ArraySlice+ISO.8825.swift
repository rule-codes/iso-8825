public import ISO_8824

extension ArraySlice: ISO.`8825`.DER.Serializable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.DER.Parseable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.DER.ImplicitlyTaggable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.BER.Serializable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.BER.Parseable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.BER.ImplicitlyTaggable where Element == UInt8 {}

extension ArraySlice: @retroactive ISO.`8824`.Integer.Representable where Element == UInt8 {

    @inlinable
    public static var isSigned: Bool {
        return false
    }

    @inlinable
    public func withBigEndianIntegerBytes<ReturnType, E: Swift::Error>(
        _ body: (ArraySlice<UInt8>) throws(E) -> ReturnType
    ) throws(E) -> ReturnType {
        return try body(self)
    }
}

extension ArraySlice: ISO.`8825`.Integer.Representable where Element == UInt8 {
    @inlinable
    public init(derIntegerBytes: ArraySlice<UInt8>) throws(ISO.`8824`.Error) {
        self = derIntegerBytes
    }

    @inlinable
    public init(berIntegerBytes: ArraySlice<UInt8>) throws(ISO.`8824`.Error) {
        self = berIntegerBytes
    }
}

extension ArraySlice where Element == UInt8 {
    @inlinable
    package mutating func _readLength(_ minimalEncoding: Bool) throws(ISO.`8824`.Error) -> ISO.`8825`.Length? {
        guard let firstByte = self.popFirst() else {
            return nil
        }

        switch firstByte {
        case 0x80:
            return .indefinite

        case let val where val & 0x80 == 0x80:

            let fieldLength = Int(val & 0x7F)
            guard self.count >= fieldLength else {
                return nil
            }

            let lengthBytes = self.prefix(fieldLength)
            self = self.dropFirst(fieldLength)
            let length = try UInt(bigEndianBytes: lengthBytes)

            if minimalEncoding {

                let requiredBits = UInt.bitWidth - length.leadingZeroBitCount
                switch requiredBits {
                case 0...7:

                    throw ISO.`8824`.Error.unsupportedFieldLength(
                        reason:
                            "Field length encoded in long form, but DER requires \(length) to be encoded in short form"
                    )

                case 8...:

                    let requiredBytes = (requiredBits + 7) / 8
                    if fieldLength > requiredBytes {
                        throw ISO.`8824`.Error.unsupportedFieldLength(
                            reason: "Field length encoded in excessive number of bytes"
                        )
                    }

                default:

                    throw ISO.`8824`.Error.unsupportedFieldLength(
                        reason: "Correctness error: computed required bits as \(requiredBits)"
                    )
                }
            }

            return .definite(length)

        case let val:

            return .definite(UInt(val))
        }
    }
}
