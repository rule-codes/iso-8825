public import ISO_8824

extension ISO.`8825`.`1` {
    @usableFromInline
    package enum Length: Sendable {
        case indefinite
        case definite(_: UInt)
    }
}
