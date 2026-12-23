public import ISO_8824

extension ISO.`8825`.`1` {

    @usableFromInline
    struct TLV {

        @usableFromInline
        var identifier: ISO.`8824`.`1`.Identifier

        @usableFromInline
        var depth: Int

        @usableFromInline
        var isConstructed: Bool

        @usableFromInline
        var encodedBytes: ArraySlice<UInt8>

        @usableFromInline
        var dataBytes: ArraySlice<UInt8>

        @inlinable
        init(
            identifier: ISO.`8824`.`1`.Identifier,
            depth: Int,
            isConstructed: Bool,
            encodedBytes: ArraySlice<UInt8>,
            dataBytes: ArraySlice<UInt8> = []
        ) {
            self.identifier = identifier
            self.depth = depth
            self.isConstructed = isConstructed
            self.encodedBytes = encodedBytes
            self.dataBytes = dataBytes
        }
    }
}

extension ISO.`8825`.`1`.TLV: Hashable {}

extension ISO.`8825`.`1`.TLV: Sendable {}
