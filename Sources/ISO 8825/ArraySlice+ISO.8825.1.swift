public import ISO_8824

extension ArraySlice: ISO.`8825`.`1`.DER.Serializable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.DER.Parseable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.DER.ImplicitlyTaggable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.BER.Serializable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.BER.Parseable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.BER.ImplicitlyTaggable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.Integer.Representable where Element == UInt8 {
    @inlinable
    @_disfavoredOverload
    public init(derIntegerBytes: ArraySlice<UInt8>) throws(ISO.`8824`.`1`.Error) {
        self = derIntegerBytes
    }

    @inlinable
    @_disfavoredOverload
    public init(berIntegerBytes: ArraySlice<UInt8>) throws(ISO.`8824`.`1`.Error) {
        self = berIntegerBytes
    }
}

extension ArraySlice where Element == UInt8 {
    @inlinable
    package mutating func _popEndMarker() -> Bool {
        guard self.first == 0, self.dropFirst().first == 0 else {
            return false
        }
        self = self.dropFirst(2)
        return true
    }

    @inlinable
    package mutating func _readLength(_ minimalEncoding: Bool) throws(ISO.`8824`.`1`.Error) -> ISO.`8825`.`1`.Length? {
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

                    throw ISO.`8824`.`1`.Error.unsupportedFieldLength(
                        reason:
                            "Field length encoded in long form, but DER requires \(length) to be encoded in short form"
                    )

                case 8...:

                    let requiredBytes = (requiredBits + 7) / 8
                    if fieldLength > requiredBytes {
                        throw ISO.`8824`.`1`.Error.unsupportedFieldLength(
                            reason: "Field length encoded in excessive number of bytes"
                        )
                    }

                default:

                    throw ISO.`8824`.`1`.Error.unsupportedFieldLength(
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
