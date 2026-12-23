import ISO_8824

enum TestIdentifier {
    static let idEcPublicKey: ISO.`8824`.`1`.ObjectIdentifier = [1, 2, 840, 10_045, 2, 1]
    static let secp256r1: ISO.`8824`.`1`.ObjectIdentifier = [1, 2, 840, 10_045, 3, 1, 7]
    static let secp384r1: ISO.`8824`.`1`.ObjectIdentifier = [1, 3, 132, 0, 34]
    static let secp521r1: ISO.`8824`.`1`.ObjectIdentifier = [1, 3, 132, 0, 35]
}
