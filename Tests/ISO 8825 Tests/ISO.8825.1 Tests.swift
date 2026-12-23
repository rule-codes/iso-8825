import ISO_8825
import Testing

@Suite
struct `ISO.8825.1 Tests` {
    @Test
    func `the old paths name the types of part 1`() {
        #expect(ISO.`8825`.`Any`.self == ISO.`8825`.`1`.`Any`.self)
        #expect(ISO.`8825`.BER.self == ISO.`8825`.`1`.BER.self)
        #expect(ISO.`8825`.DER.Serializer.self == ISO.`8825`.`1`.DER.Serializer.self)
        #expect(ISO.`8825`.Node.Content.self == ISO.`8825`.`1`.Node.Content.self)
    }
}
