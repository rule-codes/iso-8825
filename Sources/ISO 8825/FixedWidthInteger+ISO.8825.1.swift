public import ISO_8824

extension Swift.FixedWidthInteger {
    @inlinable
    package init<Bytes: Swift.Collection>(bigEndianBytes bytes: Bytes) throws(ISO.`8824`.`1`.Error)
    where Bytes.Element == UInt8 {
        guard bytes.count <= (Self.bitWidth / 8) else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(
                reason: "Unable to treat \(bytes.count) bytes as a \(Self.self)"
            )
        }

        self = 0

        var shift = (bytes.count &* 8) &- 8

        var index = bytes.startIndex
        while shift >= 0 {
            self |= Self(truncatingIfNeeded: bytes[index]) << shift
            bytes.formIndex(after: &index)
            shift &-= 8
        }
    }
}

extension FixedWidthInteger {

    @inlinable
    package var neededBytes: Int {
        let neededBits = self.bitWidth - self.leadingZeroBitCount
        return (neededBits + 7) / 8
    }
}
