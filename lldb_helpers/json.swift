import Foundation

func $json(_ input: Any) -> NSString {
  do {
    let object: Any
    if let data = input as? Data {
      object = try JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)
    } else {
      object = input
    }
    guard JSONSerialization.isValidJSONObject([object]) else {
      return "Value cannot be represented as JSON"
    }
    let data = try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .fragmentsAllowed])
    return String(decoding: data, as: UTF8.self) as NSString
  } catch {
    return "Invalid JSON: \(error.localizedDescription)" as NSString
  }
}
