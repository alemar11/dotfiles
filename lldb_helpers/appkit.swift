import AppKit
import QuartzCore

// MARK: - Window and view lookup

extension NSView {
  /// Use NSView.root(in: window) to inspect a different window.
  static var root: NSView? {
    (NSApp?.keyWindow ?? NSApp?.mainWindow ?? NSApp?.orderedWindows.first)?.contentView
  }

  static func root(in window: NSWindow) -> NSView? {
    window.contentView
  }

  func tree() -> UnfoldSequence<NSView, [NSView]> {
    sequence(state: [self]) { stack in
      guard let view = stack.popLast() else { return nil }
      stack.append(contentsOf: view.subviews.reversed())
      return view
    }
  }

  /// Matches labels and editable text fields.
  func grep(_ pattern: String, ignoringCase: Bool = false) -> [NSTextField] {
    tree().compactMap { $0 as? NSTextField }.filter {
      $0.stringValue.range(of: pattern, options: ignoringCase ? .caseInsensitive : []) != nil
    }
  }

  static func first(in root: NSView) -> Self? {
    root.first { _ in true }
  }

  /// po NSView.root?.first { (button: NSButton) in button.title == "OK" }
  func first<T: NSView>(where match: (T) -> Bool) -> T? {
    for case let view as T in tree() where match(view) {
      return view
    }
    return nil
  }
}

// MARK: - Live changes

extension NSView {
  /// Offsets use the superview's coordinates. Auto Layout may undo the change.
  func nudge(_ dx: CGFloat, _ dy: CGFloat) {
    frame = frame.offsetBy(dx: dx, dy: dy)
    window?.displayIfNeeded()
    CATransaction.flush()
  }

  /// Skip labels and keep the active field editor in sync.
  func fillText(_ text: String) {
    guard let field = first(where: { (field: NSTextField) in field.isEditable }) else { return }
    field.stringValue = text
    field.currentEditor()?.string = text
    NotificationCenter.default.post(name: NSControl.textDidChangeNotification, object: field)
    field.window?.displayIfNeeded()
    CATransaction.flush()
  }

  /// Relative paths use the app's temporary directory.
  func screenshot(_ path: String = "view.png") {
    guard !bounds.isEmpty, let bitmap = bitmapImageRepForCachingDisplay(in: bounds) else {
      print("Cannot capture this view")
      return
    }
    cacheDisplay(in: bounds, to: bitmap)
    guard let png = bitmap.representation(using: .png, properties: [:]) else {
      print("Cannot encode this view as PNG")
      return
    }
    let url = URL(fileURLWithPath: path, relativeTo: FileManager.default.temporaryDirectory)
    do {
      try png.write(to: url, options: .atomic)
      print(url.path)
    } catch {
      print("Failed to write \(url.path): \(error)")
    }
  }
}
