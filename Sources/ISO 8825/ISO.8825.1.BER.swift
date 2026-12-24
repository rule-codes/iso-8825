public import ISO_8824

extension ISO.`8825`.`1` {

    public enum BER {}
}

@available(*, unavailable)
extension ISO.`8825`.`1`.BER: Sendable {}

extension ISO.`8825`.`1`.BER {
    @inlinable
    public static func parse(_ data: [UInt8]) throws(ISO.`8824`.`1`.Error) -> ISO.`8825`.`1`.Node {
        try parse(ArraySlice(data))
    }

    @inlinable
    public static func parse(_ data: ArraySlice<UInt8>) throws(ISO.`8824`.`1`.Error) -> ISO.`8825`.`1`.Node {
        try ISO.`8825`.`1`.TLV.Parser.parse(data, encoding: .basic)
    }
}

extension ISO.`8825`.`1`.BER {

    @inlinable
    public static func sequence<T, E: ISO.`8825`.`1`.Failure>(
        _ node: ISO.`8825`.`1`.Node,
        identifier: ISO.`8824`.`1`.Identifier,
        _ builder: (inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(E) -> T
    ) throws(E) -> T {
        return try ISO.`8825`.`1`.DER.sequence(node, identifier: identifier, builder)
    }

    @inlinable
    public static func sequence<T: ISO.`8825`.`1`.BER.Parseable>(
        of: T.Type = T.self,
        identifier: ISO.`8824`.`1`.Identifier,
        rootNode: ISO.`8825`.`1`.Node
    ) throws(T.ASN1Failure) -> [T] {
        guard rootNode.identifier == identifier, case .constructed(let nodes) = rootNode.content
        else {
            throw T.ASN1Failure(.unexpectedFieldType(rootNode.identifier))
        }

        return try nodes.map { (node: ISO.`8825`.`1`.Node) throws(T.ASN1Failure) -> T in
            try T(berEncoded: node)
        }
    }

    @inlinable
    public static func sequence<T: ISO.`8825`.`1`.BER.Parseable>(
        of: T.Type = T.self,
        identifier: ISO.`8824`.`1`.Identifier,
        nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator
    ) throws(T.ASN1Failure) -> [T] {
        guard let node = nodes.next() else {

            throw T.ASN1Failure(.invalidASN1Object(reason: "No sequence node available for \(T.self) and identifier \(identifier)"))
        }

        return try sequence(of: T.self, identifier: identifier, rootNode: node)
    }

    @inlinable
    public static func set<T, E: ISO.`8825`.`1`.Failure>(
        _ node: ISO.`8825`.`1`.Node,
        identifier: ISO.`8824`.`1`.Identifier,
        _ builder: (inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(E) -> T
    ) throws(E) -> T {

        return try sequence(node, identifier: identifier, builder)
    }

    @inlinable
    public static func set<T: ISO.`8825`.`1`.BER.Parseable>(
        of: T.Type = T.self,
        identifier: ISO.`8824`.`1`.Identifier,
        nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator
    ) throws(T.ASN1Failure) -> [T] {
        guard let node = nodes.next() else {

            throw T.ASN1Failure(.invalidASN1Object(reason: "No set node available for \(T.self) and identifier \(identifier)"))
        }

        return try Self.set(of: T.self, identifier: identifier, rootNode: node)
    }

    @inlinable
    public static func set<T: ISO.`8825`.`1`.BER.Parseable>(
        of type: T.Type = T.self,
        identifier: ISO.`8824`.`1`.Identifier,
        rootNode: ISO.`8825`.`1`.Node
    ) throws(T.ASN1Failure) -> [T] {
        try T.ASN1Failure.encoding { () throws(ISO.`8824`.`1`.Error) in try self.lazySet(of: type, identifier: identifier, rootNode: rootNode) }
            .map { (element: Result<T, T.ASN1Failure>) throws(T.ASN1Failure) -> T in
                try element.get()
            }
    }

    @inlinable
    public static func lazySet<T: ISO.`8825`.`1`.BER.Parseable>(
        of: T.Type = T.self,
        identifier: ISO.`8824`.`1`.Identifier,
        rootNode: ISO.`8825`.`1`.Node
    ) throws(ISO.`8824`.`1`.Error) -> ISO.`8825`.`1`.Members<T> {
        guard rootNode.identifier == identifier, case .constructed(let nodes) = rootNode.content
        else {
            throw ISO.`8824`.`1`.Error.unexpectedFieldType(rootNode.identifier)
        }

        return .init(
            nodes.lazy.map { node in
                Result { () throws(T.ASN1Failure) -> T in try T(berEncoded: node) }
            }
        )
    }
}

extension ISO.`8825`.`1`.BER {

    @inlinable
    public static func optionalExplicitlyTagged<T, E: ISO.`8825`.`1`.Failure>(
        _ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        tagNumber: UInt,
        tagClass: ISO.`8824`.`1`.Identifier.Class,
        _ builder: (ISO.`8825`.`1`.Node) throws(E) -> T
    ) throws(E) -> T? {
        return try ISO.`8825`.`1`.DER.optionalExplicitlyTagged(
            &nodes,
            tagNumber: tagNumber,
            tagClass: tagClass,
            builder
        )
    }
}

extension ISO.`8825`.`1`.BER {

    @inlinable
    public static func optionalImplicitlyTagged<T: ISO.`8825`.`1`.BER.ImplicitlyTaggable>(
        _ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        tag: ISO.`8824`.`1`.Identifier = T.defaultIdentifier
    ) throws(T.ASN1Failure) -> T? {
        var localNodesCopy = nodes
        guard let node = localNodesCopy.next() else {

            return nil
        }

        guard node.identifier == tag else {

            return nil
        }

        return try T(berEncoded: &nodes, withIdentifier: tag)
    }

    @inlinable
    public static func optionalImplicitlyTagged<Result, E: Swift::Error>(
        _ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        tagNumber: UInt,
        tagClass: ISO.`8824`.`1`.Identifier.Class,
        _ builder: (ISO.`8825`.`1`.Node) throws(E) -> Result
    ) throws(E) -> Result? {
        return try ISO.`8825`.`1`.DER.optionalImplicitlyTagged(
            &nodes,
            tagNumber: tagNumber,
            tagClass: tagClass,
            builder
        )
    }
}

extension ISO.`8825`.`1`.BER {

    @inlinable
    public static func decodeDefault<T: ISO.`8825`.`1`.BER.Parseable & Equatable, E: ISO.`8825`.`1`.Failure>(
        _ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        identifier: ISO.`8824`.`1`.Identifier,
        defaultValue: T,
        _ builder: (ISO.`8825`.`1`.Node) throws(E) -> T
    ) throws(E) -> T {

        var localNodesCopy = nodes
        guard let node = localNodesCopy.next() else {

            return defaultValue
        }

        guard node.identifier == identifier else {

            return defaultValue
        }

        nodes = localNodesCopy

        return try builder(node)
    }

    @inlinable
    public static func decodeDefault<T: ISO.`8825`.`1`.BER.Parseable & Equatable>(
        _ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        identifier: ISO.`8824`.`1`.Identifier,
        defaultValue: T
    ) throws(T.ASN1Failure) -> T {
        return try Self.decodeDefault(&nodes, identifier: identifier, defaultValue: defaultValue) {
            (node: ISO.`8825`.`1`.Node) throws(T.ASN1Failure) -> T in
            try T(berEncoded: node)
        }
    }

    @inlinable
    public static func decodeDefault<T: ISO.`8825`.`1`.BER.ImplicitlyTaggable & Equatable>(
        _ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        defaultValue: T
    ) throws(T.ASN1Failure) -> T {
        return try Self.decodeDefault(
            &nodes,
            identifier: T.defaultIdentifier,
            defaultValue: defaultValue
        )
    }

    @inlinable
    public static func decodeDefaultExplicitlyTagged<T: ISO.`8825`.`1`.BER.Parseable & Equatable, E: ISO.`8825`.`1`.Failure>(
        _ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        tagNumber: UInt,
        tagClass: ISO.`8824`.`1`.Identifier.Class,
        defaultValue: T,
        _ builder: (ISO.`8825`.`1`.Node) throws(E) -> T
    ) throws(E) -> T {
        guard
            let result = try optionalExplicitlyTagged(
                &nodes,
                tagNumber: tagNumber,
                tagClass: tagClass,
                builder
            )
        else {
            return defaultValue
        }

        return result
    }

    @inlinable
    public static func decodeDefaultExplicitlyTagged<T: ISO.`8825`.`1`.BER.Parseable & Equatable>(
        _ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        tagNumber: UInt,
        tagClass: ISO.`8824`.`1`.Identifier.Class,
        defaultValue: T
    ) throws(T.ASN1Failure) -> T {
        return try Self.decodeDefaultExplicitlyTagged(
            &nodes,
            tagNumber: tagNumber,
            tagClass: tagClass,
            defaultValue: defaultValue
        ) { (node: ISO.`8825`.`1`.Node) throws(T.ASN1Failure) -> T in
            try T(berEncoded: node)
        }
    }
}

extension ISO.`8825`.`1`.BER {

    @inlinable
    public static func explicitlyTagged<T, E: ISO.`8825`.`1`.Failure>(
        _ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        tagNumber: UInt,
        tagClass: ISO.`8824`.`1`.Identifier.Class,
        _ builder: (ISO.`8825`.`1`.Node) throws(E) -> T
    ) throws(E) -> T {
        return try ISO.`8825`.`1`.DER.explicitlyTagged(
            &nodes,
            tagNumber: tagNumber,
            tagClass: tagClass,
            builder
        )
    }

    @inlinable
    public static func explicitlyTagged<T, E: ISO.`8825`.`1`.Failure>(
        _ node: ISO.`8825`.`1`.Node,
        tagNumber: UInt,
        tagClass: ISO.`8824`.`1`.Identifier.Class,
        _ builder: (ISO.`8825`.`1`.Node) throws(E) -> T
    ) throws(E) -> T {
        return try ISO.`8825`.`1`.DER.explicitlyTagged(
            node,
            tagNumber: tagNumber,
            tagClass: tagClass,
            builder
        )
    }
}
