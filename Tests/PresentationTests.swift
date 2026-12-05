import Foundation
import CoreGraphics
@main struct PresentationTests {
 static func main() throws {
  let legacy = try JSONDecoder().decode(Configuration.self, from: Data("{}".utf8))
  precondition(legacy.presentation.script.isEmpty && !legacy.automaticUpdates)
  var config = legacy; config.mode = .presentation; config.presentation.script = "First paragraph.\n\n第二段。"; config.presentation.fontSize = 26
  let restored = try JSONDecoder().decode(Configuration.self, from: JSONEncoder().encode(config))
  precondition(restored.mode == .presentation && restored.presentation.script == config.presentation.script && restored.presentation.readingFontSize == 26)
  var script = PresentationSettings(); script.fontSize = 999; precondition(script.readingFontSize == 40); script.fontSize = -100; precondition(script.readingFontSize == 14)
  let screen = CGRect(x: 0, y: 0, width: 1200, height: 800), current = CGRect(x: 90, y: 300, width: 1000, height: 450)
  let reader = AssistantPanelGeometry.frame(current: current, screen: screen, listening: true, expanded: true, image: true, error: true, warning: true, presentation: true)
  precondition(reader.width == 660 && reader.height == 370 && reader.maxY == current.maxY)
  let collapsed = AssistantPanelGeometry.frame(current: reader, screen: screen, listening: false, expanded: false, image: false, error: false, warning: false)
  precondition(collapsed.height == 110 && collapsed.maxY == reader.maxY)
  print("5 presentation persistence, migration, text-size and anchored geometry checks passed.")
 }
}
