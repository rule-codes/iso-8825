import ISO_8824
import ISO_8825

struct SEC1PrivateKey: ISO.`8825`.`1`.DER.ImplicitlyTaggable {
    var algorithm: RFC5480AlgorithmIdentifier?

    var privateKey: ISO.`8824`.`1`.OctetString

    var publicKey: ISO.`8824`.`1`.BitString?

    init(
        derEncoded rootNode: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        self = try ISO.`8825`.`1`.DER.sequence(rootNode, identifier: identifier) {
            nodes throws(ISO.`8824`.`1`.Error) in
            let version = try Int(derEncoded: &nodes)
            guard 1 == version else {
                throw ISO.`8824`.`1`.Error.invalidASN1Object(reason: "Invalid version")
            }

            let privateKey = try ISO.`8824`.`1`.OctetString(derEncoded: &nodes)
            let parameters = try ISO.`8825`.`1`.DER.optionalExplicitlyTagged(
                &nodes,
                tagNumber: 0,
                tagClass: .contextSpecific
            ) { node throws(ISO.`8824`.`1`.Error) in
                return try ISO.`8824`.`1`.ObjectIdentifier(derEncoded: node)
            }
            let publicKey = try ISO.`8825`.`1`.DER.optionalExplicitlyTagged(
                &nodes,
                tagNumber: 1,
                tagClass: .contextSpecific
            ) { node throws(ISO.`8824`.`1`.Error) in
                return try ISO.`8824`.`1`.BitString(derEncoded: node)
            }

            return try .init(privateKey: privateKey, algorithm: parameters, publicKey: publicKey)
        }
    }

    private init(
        privateKey: ISO.`8824`.`1`.OctetString,
        algorithm: ISO.`8824`.`1`.ObjectIdentifier?,
        publicKey: ISO.`8824`.`1`.BitString?
    ) throws(ISO.`8824`.`1`.Error) {
        self.privateKey = privateKey
        self.publicKey = publicKey
        self.algorithm = try algorithm.map { algorithmOID throws(ISO.`8824`.`1`.Error) in
            switch algorithmOID {
            case TestIdentifier.secp256r1:
                return .ecdsaP256

            case TestIdentifier.secp384r1:
                return .ecdsaP384

            case TestIdentifier.secp521r1:
                return .ecdsaP521

            default:
                throw ISO.`8824`.`1`.Error.invalidASN1Object(reason: "Invalid algorithm ID")
            }
        }
    }

    init(privateKey: [UInt8], algorithm: RFC5480AlgorithmIdentifier?, publicKey: [UInt8]) {
        self.privateKey = ISO.`8824`.`1`.OctetString(contentBytes: privateKey[...])
        self.algorithm = algorithm

        do throws(ISO.`8824`.`1`.Error) {
            self.publicKey = try ISO.`8824`.`1`.BitString(bytes: publicKey[...])
        } catch {
            preconditionFailure("Test public key bytes must form a valid bit string: \(error)")
        }
    }
}

extension SEC1PrivateKey {
    static var defaultIdentifier: ISO.`8824`.`1`.Identifier {
        return .sequence
    }

    func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        try coder.appendConstructedNode(identifier: identifier) { coder throws(ISO.`8824`.`1`.Error) in
            try coder.serialize(1)
            try coder.serialize(privateKey)

            if let algorithm {
                let oid: ISO.`8824`.`1`.ObjectIdentifier
                switch algorithm {
                case .ecdsaP256:
                    oid = TestIdentifier.secp256r1

                case .ecdsaP384:
                    oid = TestIdentifier.secp384r1

                case .ecdsaP521:
                    oid = TestIdentifier.secp521r1

                default:
                    throw ISO.`8824`.`1`.Error.invalidASN1Object(reason: "Unsupported algorithm")
                }

                try coder.serialize(
                    oid,
                    explicitlyTaggedWithTagNumber: 0,
                    tagClass: .contextSpecific
                )
            }

            if let publicKey {
                try coder.serialize(
                    publicKey,
                    explicitlyTaggedWithTagNumber: 1,
                    tagClass: .contextSpecific
                )
            }
        }
    }
}
