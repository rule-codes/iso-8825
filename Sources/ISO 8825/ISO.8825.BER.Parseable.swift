public import ISO_8824

extension ISO.`8825`.BER {
    public protocol Parseable: ISO.`8825`.DER.Parseable {

        init(berEncoded node: ISO.`8825`.Node) throws(ISO.`8824`.Error)
    }
}

extension ISO.`8825`.BER.Parseable {

    @inlinable
    public init(berEncoded node: ISO.`8825`.Node) throws(ISO.`8824`.Error) {
        try self.init(derEncoded: node)
    }

    @inlinable
    public init(
        berEncoded sequenceNodeIterator: inout ISO.`8825`.Node.Collection.Iterator
    ) throws(ISO.`8824`.Error) {
        guard let node = sequenceNodeIterator.next() else {
            throw ISO.`8824`.Error.invalidASN1Object(
                reason: "Unable to decode \(Self.self), no ASN.1 nodes to decode"
            )
        }

        try self.init(berEncoded: node)
    }

    @inlinable
    public init(berEncoded: [UInt8]) throws(ISO.`8824`.Error) {
        try self.init(berEncoded: ISO.`8825`.BER.parse(berEncoded))
    }

    @inlinable
    public init(berEncoded: ArraySlice<UInt8>) throws(ISO.`8824`.Error) {
        try self.init(berEncoded: ISO.`8825`.BER.parse(berEncoded))
    }
}
