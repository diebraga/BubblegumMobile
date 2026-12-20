import Foundation
import CoreGraphics

let cases = [
    ("https://www.duolingo.com/learn", true),
    ("https://duolingo.com", true),
    ("https://fr.duolingo.com:443", true),
    ("http://duolingo.com", false),
    ("https://fake-duolingo.com", false),
    ("https://www.duolingo.com.example.org", false),
    ("https://duolingo.com@evil.example", false),
    ("https://other.example@duolingo.com", false),
    ("https://duolingo.com:8080", false),
    ("javascript:alert(1)", false),
    ("file:///tmp/duolingo.com", false)
]
for (input, expected) in cases {
    precondition(Policy.allowed(URL(string: input)) == expected, input)
}
let size = CGSize(width: 390, height: 720)
precondition(Policy.clamp(CGPoint(x: -99, y: 920), size: size, side: 120) == CGPoint(x: 0, y: 600))
precondition(Policy.clamp(CGPoint(x: 600, y: -52), size: size, side: 120) == CGPoint(x: 270, y: 0))
precondition(Policy.clamp(CGPoint(x: 12, y: 50), size: size, side: 120) == CGPoint(x: 12, y: 50))
print("14 checks passed")
