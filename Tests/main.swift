import Foundation

struct TestFailure: Error, CustomStringConvertible {
    let description: String
}

func require(_ condition: @autoclosure () -> Bool, _ message: String) throws {
    if !condition() { throw TestFailure(description: message) }
}

func move(_ direction: SnakeDirection, in state: inout SnakeGameState) {
    state.queueDirection(direction)
    state.step()
}

func testMovingIntoVacatingTail() throws {
    var state = SnakeGameState(rows: 3, cols: 4, seed: 1)
    move(.down, in: &state)
    move(.left, in: &state)
    let tail = state.snake.last
    let length = state.snake.count
    let score = state.score
    try require(length == 4, "fixture must grow before the tail move")
    move(.up, in: &state)
    try require(!state.isGameOver, "moving into the vacating tail must remain playable")
    try require(state.snake.first == tail, "head must occupy the previous tail cell")
    try require(state.snake.count == length && state.score == score, "tail move must not grow")
    try require(Set(state.snake).count == length, "tail move must not duplicate a cell")
}

func testCompletingTheBoard() throws {
    var state = SnakeGameState(rows: 2, cols: 4, seed: 1)
    let cycle: [SnakeDirection] = [.right, .up, .left, .left, .left, .down, .right, .right]
    for step in 0..<64 {
        if state.isGameOver { break }
        move(cycle[step % cycle.count], in: &state)
    }
    try require(state.isGameOver, "a full board must end the game")
    try require(state.snake.count == 8 && Set(state.snake).count == 8, "all board cells must be occupied")
    try require(state.food == nil, "a completed board must have no food")
    try require(state.score == 5, "each of the five remaining cells must count once")
    let snake = state.snake
    state.step()
    try require(state.snake == snake && state.score == 5, "ticks after completion must do nothing")
}

func testWallPauseAndReverseControls() throws {
    var state = SnakeGameState(rows: 3, cols: 4, seed: 1)
    let original = state.snake
    state.togglePause()
    state.step()
    try require(state.snake == original, "paused ticks must do nothing")
    state.togglePause()
    move(.left, in: &state)
    try require(state.direction == .right, "immediate reversal must be ignored")
    try require(!state.isGameOver, "the valid first step must remain playable")
    state.step()
    try require(state.isGameOver, "moving through the wall must still end the game")
}

let tests: [(String, () throws -> Void)] = [
    ("vacating tail", testMovingIntoVacatingTail),
    ("complete board", testCompletingTheBoard),
    ("wall, pause and reversal controls", testWallPauseAndReverseControls)
]
var failures = 0
for (name, test) in tests {
    do { try test(); print("PASS: \(name)") }
    catch { failures += 1; print("FAIL: \(name): \(error)") }
}
if failures > 0 { exit(1) }
