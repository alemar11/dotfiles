import AppKit

// Keep vh and al available before lh, using public AppKit APIs.
@MainActor
func $appKitTrace(constraints: Bool) -> NSString {
  guard let root = (NSApp?.keyWindow ?? NSApp?.mainWindow ?? NSApp?.orderedWindows.first)?.contentView else {
    return "No window with a content view."
  }
  var lines: [String] = []
  var stack = [(root, "")]
  while let (view, indent) = stack.popLast() {
    lines.append("\(indent)\(type(of: view)) \(view.frame)")
    if constraints {
      if view.hasAmbiguousLayout { lines.append(indent + "  Ambiguous layout") }
      for constraint in view.constraints {
        lines.append("\(indent)  \(constraint)")
      }
    }
    for child in view.subviews.reversed() {
      stack.append((child, indent + "  "))
    }
  }
  return lines.joined(separator: "\n") as NSString
}
