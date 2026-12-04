public import ISO_8824

extension ISO.`8825` {

    @usableFromInline
    struct TLV {

        @usableFromInline
        var identifier: ISO.`8824`.Identifier

        @usableFromInline
        var depth: Int

        @usableFromInline
        var isConstructed: Bool

        @usableFromInline
        var encodedBytes: ArraySlice<UInt8>

        @usableFromInline
        var dataBytes: ArraySlice<UInt8>?

        @inlinable
        init(
            identifier: ISO.`8824`.Identifier,
            depth: Int,
            isConstructed: Bool,
            encodedBytes: ArraySlice<UInt8>,
            dataBytes: ArraySlice<UInt8>? = nil
        ) {
            self.identifier = identifier
            self.depth = depth
            self.isConstructed = isConstructed
            self.encodedBytes = encodedBytes
            self.dataBytes = dataBytes
        }
    }
}

extension ISO.`8825`.TLV: Hashable {}

extension ISO.`8825`.TLV: Sendable {}

extension ISO.`8825`.TLV: CustomStringConvertible {
    @inlinable
    var description: String {
        return
            "ISO.8825.TLV(identifier: \(self.identifier), depth: \(self.depth), dataBytes: \(self.dataBytes?.count ?? 0))"
    }
}

extension ISO.`8825`.TLV {
    @inlinable
    var isEndMarker: Bool {
        self.identifier.tagClass == .universal
            && self.identifier.tagNumber == 0
            && self.isConstructed == false
            && self.encodedBytes.elementsEqual([0x00, 0x00])
    }
}
