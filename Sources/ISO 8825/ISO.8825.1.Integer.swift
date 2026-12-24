public import ISO_8824

extension ISO.`8825`.`1` {

    public enum Integer {}
}

@available(*, unavailable)
extension ISO.`8825`.`1`.Integer: Sendable {}

extension Span<UInt8> {
    @inlinable
    package var _leadingExcessCount: Int {
        guard let last = indices.last, self[0] == 0 || self[0] == 0xFF else {
            return 0
        }

        var excess = 0
        while excess < last, self[excess] == self[0], self[excess + 1]._topBitSet == self[0]._topBitSet {
            excess += 1
        }
        return excess
    }
}

extension UInt8 {
    @inlinable
    package var _topBitSet: Bool {
        return (self & 0x80) != 0
    }
}
