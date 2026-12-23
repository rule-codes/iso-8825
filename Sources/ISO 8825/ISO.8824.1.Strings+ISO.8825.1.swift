public import ISO_8824

extension ISO.`8824`.`1`.UTF8String: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        let content = try ISO.`8824`.`1`.OctetString(derEncoded: node, withIdentifier: identifier).bytes
        try self.init(contentBytes: content)
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        let content = try ISO.`8824`.`1`.OctetString(berEncoded: node, withIdentifier: identifier).bytes
        try self.init(contentBytes: content)
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        let octet = ISO.`8824`.`1`.OctetString(contentBytes: self.bytes)
        try octet.serialize(into: &coder, withIdentifier: identifier)
    }
}

extension ISO.`8824`.`1`.TeletexString: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self.init(
            contentBytes: try ISO.`8824`.`1`.OctetString(derEncoded: node, withIdentifier: identifier)
                .bytes
        )
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self.init(
            contentBytes: try ISO.`8824`.`1`.OctetString(berEncoded: node, withIdentifier: identifier)
                .bytes
        )
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        let octet = ISO.`8824`.`1`.OctetString(contentBytes: self.bytes)
        try octet.serialize(into: &coder, withIdentifier: identifier)
    }
}

extension ISO.`8824`.`1`.PrintableString: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {

        self = try Self(
            contentBytes: ISO.`8824`.`1`.OctetString(derEncoded: node, withIdentifier: identifier).bytes
        )
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self = try Self(
            contentBytes: ISO.`8824`.`1`.OctetString(berEncoded: node, withIdentifier: identifier).bytes
        )
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        let octet = ISO.`8824`.`1`.OctetString(contentBytes: self.bytes)
        try octet.serialize(into: &coder, withIdentifier: identifier)
    }
}

extension ISO.`8824`.`1`.VisibleString: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self = try Self(
            contentBytes: ISO.`8824`.`1`.OctetString(derEncoded: node, withIdentifier: identifier).bytes
        )
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self = try Self(
            contentBytes: ISO.`8824`.`1`.OctetString(berEncoded: node, withIdentifier: identifier).bytes
        )
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        let octet = ISO.`8824`.`1`.OctetString(contentBytes: self.bytes)
        try octet.serialize(into: &coder, withIdentifier: identifier)
    }
}

extension ISO.`8824`.`1`.UniversalString: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self.init(
            contentBytes: try ISO.`8824`.`1`.OctetString(derEncoded: node, withIdentifier: identifier)
                .bytes
        )
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self.init(
            contentBytes: try ISO.`8824`.`1`.OctetString(berEncoded: node, withIdentifier: identifier)
                .bytes
        )
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        let octet = ISO.`8824`.`1`.OctetString(contentBytes: self.bytes)
        try octet.serialize(into: &coder, withIdentifier: identifier)
    }
}

extension ISO.`8824`.`1`.BMPString: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self.init(
            contentBytes: try ISO.`8824`.`1`.OctetString(derEncoded: node, withIdentifier: identifier)
                .bytes
        )
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self.init(
            contentBytes: try ISO.`8824`.`1`.OctetString(berEncoded: node, withIdentifier: identifier)
                .bytes
        )
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        let octet = ISO.`8824`.`1`.OctetString(contentBytes: self.bytes)
        try octet.serialize(into: &coder, withIdentifier: identifier)
    }
}

extension ISO.`8824`.`1`.IA5String: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self = try Self(
            contentBytes: ISO.`8824`.`1`.OctetString(derEncoded: node, withIdentifier: identifier).bytes
        )
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self = try Self(
            contentBytes: ISO.`8824`.`1`.OctetString(berEncoded: node, withIdentifier: identifier).bytes
        )
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        let octet = ISO.`8824`.`1`.OctetString(contentBytes: self.bytes)
        try octet.serialize(into: &coder, withIdentifier: identifier)
    }
}
