import XCTest

// Real touches, sent by XCUITest. It only measures; run.sh decides what passes.
final class TapTests: XCTestCase {
	let app = XCUIApplication(bundleIdentifier: "com.example.repro")

	// How far each bug case's Padding pushes the text right and down
	let padding: [String: CGVector] = [
		"bug-top": CGVector(dx: 0, dy: 30),
		"bug-left": CGVector(dx: 150, dy: 0),
	]

	func count(_ id: String) -> Int {
		Int(app.staticTexts["count-\(id)"].label.split(separator: " ").last!)!
	}

	func taps(_ x: CGFloat, _ y: CGFloat, _ id: String) -> Int {
		let before = count(id)
		for _ in 0..<3 {
			app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y)).tap()
			usleep(400_000)
		}
		return count(id) - before
	}

	// The smallest box around the blue (tappable) text inside the label, in points
	func blueText(_ shot: UIImage, in frame: CGRect) -> CGRect {
		let image = shot.cgImage!
		let width = image.width, height = image.height
		var pixels = [UInt8](repeating: 0, count: width * height * 4)
		let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
			space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
		context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
		let scale = CGFloat(width) / app.frame.width
		var box = CGRect.null
		for y in Int(frame.minY * scale)..<Int(frame.maxY * scale) {
			for x in Int(frame.minX * scale)..<Int(frame.maxX * scale) {
				let i = (y * width + x) * 4
				if pixels[i] < 90 && pixels[i + 1] < 90 && pixels[i + 2] > 180 {
					box = box.union(CGRect(x: CGFloat(x) / scale, y: CGFloat(y) / scale, width: 1 / scale, height: 1 / scale))
				}
			}
		}
		return box
	}

	func testTaps() {
		app.launch()
		XCTAssertTrue(app.staticTexts["label-bug-top"].waitForExistence(timeout: 60))
		sleep(2)

		let screenshot = XCUIScreen.main.screenshot()
		let attachment = XCTAttachment(screenshot: screenshot)
		let folder = ProcessInfo.processInfo.environment["OUT"]!
		try! screenshot.pngRepresentation.write(to: URL(fileURLWithPath: "\(folder)/screen.png"))
		attachment.lifetime = .keepAlways
		add(attachment)

		for id in ["bug-top", "bug-left", "control-top", "control-left", "workaround-top", "workaround-left"] {
			let text = blueText(screenshot.image, in: app.staticTexts["label-\(id)"].frame)
			XCTAssertFalse(text.isNull, "no blue text found for \(id)")
			var result = "RESULT case=\(id) textCenter=(\(Int(text.midX)),\(Int(text.midY))) tapsOnText=\(taps(text.midX, text.midY, id))/3"
			if let offset = padding[id] {
				// The same point without the Padding offset: blank space, left of or above the text
				let x = text.midX - offset.dx, y = text.midY - offset.dy
				result += " blankPoint=(\(Int(x)),\(Int(y))) tapsOnBlank=\(taps(x, y, id))/3"
			}
			print(result)
		}
	}
}
