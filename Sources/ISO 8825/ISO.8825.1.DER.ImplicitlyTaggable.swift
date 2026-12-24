public import ISO_8824

extension ISO.`8825`.`1`.DER {

    public protocol ImplicitlyTaggable: ISO.`8825`.`1`.DER.Parseable, ISO.`8825`.`1`.DER.Serializable {

        static var defaultIdentifier: ISO.`8824`.`1`.Identifier { get }

        init(
            derEncoded: ISO.`8825`.`1`.Node,
            withIdentifier identifier: ISO.`8824`.`1`.Identifier
        ) throws(ASN1Failure)

        func serialize(
            into coder: inout ISO.`8825`.`1`.DER.Serializer,
            withIdentifier identifier: ISO.`8824`.`1`.Identifier
        ) throws(ASN1Failure)
    }
}

extension ISO.`8825`.`1`.DER.ImplicitlyTaggable {

    @inlinable
    public init(
        derEncoded sequenceNodeIterator: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier = Self.defaultIdentifier
    ) throws(ASN1Failure) {
        guard let node = sequenceNodeIterator.next() else {
            throw ASN1Failure(.invalidASN1Object(reason: "Unable to decode \(Self.self), no ASN.1 nodes to decode"))
        }

        try self.init(derEncoded: node, withIdentifier: identifier)
    }

    @inlinable
    @_disfavoredOverload
    public init(
        derEncoded: [UInt8],
        withIdentifier identifier: ISO.`8824`.`1`.Identifier = Self.defaultIdentifier
    ) throws(ASN1Failure) {
        try self.init(derEncoded: ArraySlice(derEncoded), withIdentifier: identifier)
    }

    @inlinable
    @_disfavoredOverload
    public init(
        derEncoded: ArraySlice<UInt8>,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier = Self.defaultIdentifier
    ) throws(ASN1Failure) {
        try self.init(derEncoded: ASN1Failure.encoding { () throws(ISO.`8824`.`1`.Error) in try ISO.`8825`.`1`.DER.parse(derEncoded) }, withIdentifier: identifier)
    }

    @inlinable
    public init(derEncoded: ISO.`8825`.`1`.Node) throws(ASN1Failure) {
        try self.init(derEncoded: derEncoded, withIdentifier: Self.defaultIdentifier)
    }

    @inlinable
    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ASN1Failure) {
        try self.serialize(into: &coder, withIdentifier: Self.defaultIdentifier)
    }
}
