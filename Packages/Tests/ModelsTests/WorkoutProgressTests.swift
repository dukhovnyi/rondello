import Models
import Testing

struct WorkoutProgressTests {
  @Test func currentPartIsTheFirstWithoutAMark() {
    var progress = WorkoutProgress()
    #expect(progress.currentPart(of: 3) == 0)
    progress[0] = .done
    progress[1] = .skipped
    #expect(progress.currentPart(of: 3) == 2)
    progress[2] = .done
    #expect(progress.currentPart(of: 3) == nil)
    progress[1] = nil
    #expect(progress.currentPart(of: 3) == 1)
  }

  @Test func doneOutOfOrderKeepsTheCurrentPart() {
    #expect(WorkoutProgress(marks: [2: .done]).currentPart(of: 4) == 0)
  }
}
