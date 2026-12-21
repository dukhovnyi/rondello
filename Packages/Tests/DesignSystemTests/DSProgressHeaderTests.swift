import Testing
@testable import DesignSystem

@MainActor
@Suite struct DSProgressHeaderTests {
  @Test(arguments: [
    (step: 3, total: 7, expectedStep: 3, expectedTotal: 7),
    (step: 9, total: 7, expectedStep: 7, expectedTotal: 7),
    (step: -1, total: 7, expectedStep: 0, expectedTotal: 7),
    (step: 1, total: 0, expectedStep: 1, expectedTotal: 1),
  ])
  func stepIsClampedToTotal(step: Int, total: Int, expectedStep: Int, expectedTotal: Int) {
    let header = DSProgressHeader(step: step, total: total)
    #expect(header.step == expectedStep)
    #expect(header.total == expectedTotal)
  }
}
