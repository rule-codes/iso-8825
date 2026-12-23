public import ISO_8824

extension ISO.`8825` {
    public protocol Failure: Swift.Error {
        init(_ error: ISO.`8824`.Error)
    }
}

extension ISO.`8825`.Failure {
    @inlinable
    public static func encoding<Value>(_ body: () throws(ISO.`8824`.Error) -> Value) throws(Self) -> Value {
        do throws(ISO.`8824`.Error) {
            return try body()
        } catch {
            throw Self(error)
        }
    }
}

extension ISO.`8824`.Error: ISO.`8825`.Failure {
    @inlinable
    public init(_ error: ISO.`8824`.Error) {
        self = error
    }
}
