public import ISO_8824

extension ISO.`8825`.DER {

    public protocol ImplicitlyTaggable: ISO.`8825`.DER.Parseable, ISO.`8825`.DER.Serializable {

        static var defaultIdentifier: ISO.`8824`.Identifier { get }

        init(
            derEncoded: ISO.`8825`.Node,
            withIdentifier identifier: ISO.`8824`.Identifier
        ) throws(Failure)

        func serialize(
            into coder: inout ISO.`8825`.DER.Serializer,
            withIdentifier identifier: ISO.`8824`.Identifier
        ) throws(Failure)
    }
}

extension ISO.`8825`.DER.ImplicitlyTaggable {

    @inlinable
    public init(
        derEncoded sequenceNodeIterator: inout ISO.`8825`.Node.Collection.Iterator,
        withIdentifier identifier: ISO.`8824`.Identifier = Self.defaultIdentifier
    ) throws(Failure) {
        guard let node = sequenceNodeIterator.next() else {
            throw Failure(.invalidASN1Object(reason: "Unable to decode \(Self.self), no ASN.1 nodes to decode"))
        }

        try self.init(derEncoded: node, withIdentifier: identifier)
    }

    @inlinable
    public init(
        derEncoded: [UInt8],
        withIdentifier identifier: ISO.`8824`.Identifier = Self.defaultIdentifier
    ) throws(Failure) {
        try self.init(derEncoded: ArraySlice(derEncoded), withIdentifier: identifier)
    }

    @inlinable
    public init(
        derEncoded: ArraySlice<UInt8>,
        withIdentifier identifier: ISO.`8824`.Identifier = Self.defaultIdentifier
    ) throws(Failure) {
        try self.init(derEncoded: Failure.encoding { () throws(ISO.`8824`.Error) in try ISO.`8825`.DER.parse(derEncoded) }, withIdentifier: identifier)
    }

    @inlinable
    public init(derEncoded: ISO.`8825`.Node) throws(Failure) {
        try self.init(derEncoded: derEncoded, withIdentifier: Self.defaultIdentifier)
    }

    @inlinable
    public func serialize(into coder: inout ISO.`8825`.DER.Serializer) throws(Failure) {
        try self.serialize(into: &coder, withIdentifier: Self.defaultIdentifier)
    }
}
