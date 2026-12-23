public import ISO_8824

extension ISO.`8825`.`1` {

    public enum Integer {}
}

@available(*, unavailable)
extension ISO.`8825`.`1`.Integer: Sendable {}

extension RandomAccessCollection where Element == UInt8 {
    @inlinable
    package func _trimLeadingExcessBytes() -> SubSequence {
        var slice = self[startIndex..<endIndex]
        guard let first = slice.first else {

            return slice
        }

        let wholeByte: UInt8

        switch first {
        case 0:
            wholeByte = 0

        case 0xFF:
            wholeByte = 0xFF

        default:

            return slice
        }

        while slice.first == wholeByte,
            let second = slice.dropFirst().first,
            second & 0x80 == wholeByte & 0x80
        {
            slice = slice.dropFirst()
        }

        return slice
    }
}

extension UInt8 {
    @inlinable
    package var _topBitSet: Bool {
        return (self & 0x80) != 0
    }
}
