import ISO_8824
import ISO_8825

struct SubjectPublicKeyInfo: ISO.`8825`.`1`.DER.ImplicitlyTaggable, Hashable {
    var algorithmIdentifier: RFC5480AlgorithmIdentifier

    var key: ISO.`8824`.`1`.BitString

    init(
        derEncoded rootNode: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {

        self = try ISO.`8825`.`1`.DER.sequence(rootNode, identifier: identifier) {
            nodes throws(ISO.`8824`.`1`.Error) in
            let algorithmIdentifier = try RFC5480AlgorithmIdentifier(derEncoded: &nodes)
            let key = try ISO.`8824`.`1`.BitString(derEncoded: &nodes)

            return SubjectPublicKeyInfo(algorithmIdentifier: algorithmIdentifier, key: key)
        }
    }

    private init(algorithmIdentifier: RFC5480AlgorithmIdentifier, key: ISO.`8824`.`1`.BitString) {
        self.algorithmIdentifier = algorithmIdentifier
        self.key = key
    }

    internal init(algorithmIdentifier: RFC5480AlgorithmIdentifier, key: [UInt8]) {
        self.algorithmIdentifier = algorithmIdentifier

        do throws(ISO.`8824`.`1`.Error) {
            self.key = try ISO.`8824`.`1`.BitString(bytes: key[...])
        } catch {
            preconditionFailure("Test key bytes must form a valid bit string: \(error)")
        }
    }
}

extension SubjectPublicKeyInfo {
    static var defaultIdentifier: ISO.`8824`.`1`.Identifier {
        .sequence
    }

    func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        try coder.appendConstructedNode(identifier: identifier) { coder throws(ISO.`8824`.`1`.Error) in
            try coder.serialize(algorithmIdentifier)
            try coder.serialize(key)
        }
    }
}

struct RFC5480AlgorithmIdentifier: ISO.`8825`.`1`.DER.ImplicitlyTaggable, Hashable {
    var algorithm: ISO.`8824`.`1`.ObjectIdentifier

    var parameters: ISO.`8825`.`1`.`Any`?

    init(algorithm: ISO.`8824`.`1`.ObjectIdentifier, parameters: ISO.`8825`.`1`.`Any`?) {
        self.algorithm = algorithm
        self.parameters = parameters
    }

    init(
        derEncoded rootNode: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {

        self = try ISO.`8825`.`1`.DER.sequence(rootNode, identifier: identifier) {
            nodes throws(ISO.`8824`.`1`.Error) in
            let algorithmOID = try ISO.`8824`.`1`.ObjectIdentifier(derEncoded: &nodes)

            let parameters = nodes.next().map { ISO.`8825`.`1`.`Any`(derEncoded: $0) }

            return .init(algorithm: algorithmOID, parameters: parameters)
        }
    }
}

extension RFC5480AlgorithmIdentifier {
    static var defaultIdentifier: ISO.`8824`.`1`.Identifier {
        .sequence
    }

    func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        try coder.appendConstructedNode(identifier: identifier) { coder throws(ISO.`8824`.`1`.Error) in
            try coder.serialize(algorithm)
            if let parameters {
                try coder.serialize(parameters)
            }
        }
    }
}

extension RFC5480AlgorithmIdentifier {

    private static func erasedCurve(_ curve: ISO.`8824`.`1`.ObjectIdentifier) -> ISO.`8825`.`1`.`Any` {
        do throws(ISO.`8824`.`1`.Error) {
            return try ISO.`8825`.`1`.`Any`(erasing: curve)
        } catch {
            preconditionFailure("Named curve identifiers must be erasable: \(error)")
        }
    }

    static let ecdsaP256 = RFC5480AlgorithmIdentifier(
        algorithm: TestIdentifier.idEcPublicKey,

        parameters: erasedCurve(TestIdentifier.secp256r1)
    )

    static let ecdsaP384 = RFC5480AlgorithmIdentifier(
        algorithm: TestIdentifier.idEcPublicKey,

        parameters: erasedCurve(TestIdentifier.secp384r1)
    )

    static let ecdsaP521 = RFC5480AlgorithmIdentifier(
        algorithm: TestIdentifier.idEcPublicKey,

        parameters: erasedCurve(TestIdentifier.secp521r1)
    )
}
