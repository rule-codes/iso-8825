public import ISO_8824

extension ISO.`8825`.`1`.BER {
    public protocol Parseable: ISO.`8825`.`1`.DER.Parseable {

        init(berEncoded node: ISO.`8825`.`1`.Node) throws(ASN1Failure)
    }
}

extension ISO.`8825`.`1`.BER.Parseable {

    @inlinable
    public init(berEncoded node: ISO.`8825`.`1`.Node) throws(ASN1Failure) {
        try self.init(derEncoded: node)
    }

    @inlinable
    public init(
        berEncoded sequenceNodeIterator: inout ISO.`8825`.`1`.Node.Collection.Iterator
    ) throws(ASN1Failure) {
        guard let node = sequenceNodeIterator.next() else {
            throw ASN1Failure(.invalidASN1Object(reason: "Unable to decode \(Self.self), no ASN.1 nodes to decode"))
        }

        try self.init(berEncoded: node)
    }

    @inlinable
    @_disfavoredOverload
    public init(berEncoded: [UInt8]) throws(ASN1Failure) {
        try self.init(berEncoded: ArraySlice(berEncoded))
    }

    @inlinable
    @_disfavoredOverload
    public init(berEncoded: ArraySlice<UInt8>) throws(ASN1Failure) {
        try self.init(berEncoded: ASN1Failure.encoding { () throws(ISO.`8824`.`1`.Error) in try ISO.`8825`.`1`.BER.parse(berEncoded) })
    }
}
