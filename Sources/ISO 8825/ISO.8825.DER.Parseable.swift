public import ISO_8824

extension ISO.`8825`.DER {
    public protocol Parseable {

        init(derEncoded node: ISO.`8825`.Node) throws(ISO.`8824`.Error)
    }
}

extension ISO.`8825`.DER.Parseable {

    @inlinable
    public init(
        derEncoded sequenceNodeIterator: inout ISO.`8825`.Node.Collection.Iterator
    ) throws(ISO.`8824`.Error) {
        guard let node = sequenceNodeIterator.next() else {
            throw ISO.`8824`.Error.invalidASN1Object(
                reason: "Unable to decode \(Self.self), no ASN.1 nodes to decode"
            )
        }

        try self.init(derEncoded: node)
    }

    @inlinable
    public init(derEncoded: [UInt8]) throws(ISO.`8824`.Error) {
        try self.init(derEncoded: ISO.`8825`.DER.parse(derEncoded))
    }

    @inlinable
    public init(derEncoded: ArraySlice<UInt8>) throws(ISO.`8824`.Error) {
        try self.init(derEncoded: ISO.`8825`.DER.parse(derEncoded))
    }
}
