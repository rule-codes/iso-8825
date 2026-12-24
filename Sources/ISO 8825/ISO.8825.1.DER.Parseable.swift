public import ISO_8824

extension ISO.`8825`.`1`.DER {
    public protocol Parseable {
        associatedtype Failure: ISO.`8825`.`1`.Failure = ISO.`8824`.`1`.Error

        init(derEncoded node: ISO.`8825`.`1`.Node) throws(Failure)
    }
}

extension ISO.`8825`.`1`.DER.Parseable {

    @inlinable
    public init(
        derEncoded sequenceNodeIterator: inout ISO.`8825`.`1`.Node.Collection.Iterator
    ) throws(Failure) {
        guard let node = sequenceNodeIterator.next() else {
            throw Failure(.invalidASN1Object(reason: "Unable to decode \(Self.self), no ASN.1 nodes to decode"))
        }

        try self.init(derEncoded: node)
    }

    @inlinable
    @_disfavoredOverload
    public init(derEncoded: [UInt8]) throws(Failure) {
        try self.init(derEncoded: ArraySlice(derEncoded))
    }

    @inlinable
    @_disfavoredOverload
    public init(derEncoded: ArraySlice<UInt8>) throws(Failure) {
        try self.init(derEncoded: Failure.encoding { () throws(ISO.`8824`.`1`.Error) in try ISO.`8825`.`1`.DER.parse(derEncoded) })
    }
}
