import ISO_8825
import Testing

@Suite
struct `ISO.8825 Tests` {
    @Test
    func `the family's namespace is named by its number`() {
        #expect("\(ISO.`8825`.self)" == "`8825`")
    }
}
