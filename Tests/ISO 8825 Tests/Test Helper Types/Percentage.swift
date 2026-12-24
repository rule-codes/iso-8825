import ISO_8824
import ISO_8825

struct Percentage: Hashable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    typealias ASN1Failure = Failure

    var value: Int

    enum Failure: Hashable, ISO.`8825`.`1`.Failure {
        case encoding(ISO.`8824`.`1`.Error)
        case excess(Int)

        init(_ error: ISO.`8824`.`1`.Error) { self = .encoding(error) }
    }

    init(_ value: Int) { self.value = value }

    static var defaultIdentifier: ISO.`8824`.`1`.Identifier { .integer }

    init(derEncoded node: ISO.`8825`.`1`.Node, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(Failure) {
        value = try Failure.encoding { () throws(ISO.`8824`.`1`.Error) in try Int(derEncoded: node, withIdentifier: identifier) }
        try check()
    }

    init(berEncoded node: ISO.`8825`.`1`.Node, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(Failure) {
        value = try Failure.encoding { () throws(ISO.`8824`.`1`.Error) in try Int(berEncoded: node, withIdentifier: identifier) }
        try check()
    }

    func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(Failure) {
        try check()
        try Failure.encoding { () throws(ISO.`8824`.`1`.Error) in try value.serialize(into: &coder, withIdentifier: identifier) }
    }

    func check() throws(Failure) {
        guard (0...100).contains(value) else { throw .excess(value) }
    }
}
