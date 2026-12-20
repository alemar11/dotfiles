import UIKit

// MARK: - Scene and view lookup

extension UIView {
  /// Use UIView.root(in: scene) when multiple scenes are active.
  static var root: UIView? {
    let scenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .filter { $0.activationState == .foregroundActive }
    guard scenes.count == 1, let scene = scenes.first else { return nil }
    return root(in: scene)
  }

  static func root(in scene: UIWindowScene) -> UIView? {
    scene.windows.first(where: { $0.isKeyWindow })?.rootViewController?.view
  }

  /// Depth-first traversal, including the receiver.
  func tree() -> UnfoldSequence<UIView, [UIView]> {
    sequence(state: [self]) { stack in
      guard let view = stack.popLast() else { return nil }
      stack.append(contentsOf: view.subviews.reversed())
      return view
    }
  }

  /// po UIView.root?.grep("login", ignoringCase: true)
  func grep(_ pattern: String, ignoringCase: Bool = false) -> [UILabel] {
    tree().compactMap { $0 as? UILabel }.filter {
      $0.text?.range(of: pattern, options: ignoringCase ? .caseInsensitive : []) != nil
    }
  }

  /// po UIButton.first(in: someView)
  static func first(in root: UIView) -> Self? {
    root.first { _ in true }
  }

  /// po UIView.root?.first { (button: UIButton) in button.currentTitle == "Tap Me" }
  func first<T: UIView>(where match: (T) -> Bool) -> T? {
    for case let view as T in tree() where match(view) {
      return view
    }
    return nil
  }
}

// MARK: - Live changes

extension UIView {
  /// expr someView.nudge(0, 30). Auto Layout may undo this on the next layout pass.
  func nudge(_ dx: CGFloat, _ dy: CGFloat) {
    frame = frame.offsetBy(dx: dx, dy: dy)
    CATransaction.flush()
  }

  /// Sends editingChanged to registered targets.
  func fillText(_ text: String) {
    guard let field = UITextField.first(in: self) else { return }
    field.text = text
    field.sendActions(for: .editingChanged)
    CATransaction.flush()
  }

  /// Relative paths use the app's temporary directory. Absolute paths must be writable.
  /// expr someView.screenshot("view.png")
  func screenshot(_ path: String = "view.png") {
    guard !bounds.isEmpty else {
      print("Cannot capture an empty view")
      return
    }
    let url = URL(fileURLWithPath: path, relativeTo: FileManager.default.temporaryDirectory)
    var rendered = false
    let png = UIGraphicsImageRenderer(bounds: bounds).pngData { _ in
      rendered = drawHierarchy(in: bounds, afterScreenUpdates: false)
    }
    guard rendered else {
      print("Could not render the complete view hierarchy")
      return
    }
    do {
      try png.write(to: url, options: .atomic)
      print(url.path)
    } catch {
      print("Failed to write \(url.path): \(error)")
    }
  }
}
