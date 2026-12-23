//
//  BehaviourTests.swift
//  PanModalTests
//
//  Presents real modals in the sample app and looks at the pixels.
//

import XCTest
@testable import PanModal

class BehaviourTests: XCTestCase {

    /// A green modal
    class Modal: UIViewController, PanModalPresentable {
        var panScrollable: UIScrollView? { return nil }
        var height = PanModalHeight.contentHeight(300)
        var shortFormHeight: PanModalHeight { return height }
        var longFormHeight: PanModalHeight { return height }

        // These have to be here. What a subclass adds to a protocol with defaults is not seen
        var canDismiss = true
        var allowsDragToDismiss: Bool { return canDismiss }
        var allowsTapToDismiss: Bool { return canDismiss }
        var dragIndicatorBackgroundColor: UIColor { return .green }

        override func viewDidLoad() {
            super.viewDidLoad()
            view.backgroundColor = .green
        }

        var layouts = 0

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            layouts += 1
        }

        func fill(_ height: CGFloat = 200) {
            let box = UIView()
            box.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(box)
            NSLayoutConstraint.activate([
                box.heightAnchor.constraint(equalToConstant: height),
                box.topAnchor.constraint(equalTo: view.topAnchor),
                box.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                box.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                box.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
            ])
        }
    }

    /// Uses its view before it is presented, slackhq/PanModal#202
    class EarlyModal: Modal {
        init() {
            super.init(nibName: nil, bundle: nil)
            let label = UILabel()
            label.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(label)
            label.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        }

        required init?(coder: NSCoder) { fatalError() }
    }

    /// slackhq/PanModal#216
    class ViewInViewDidLoad: Modal {
        override func viewDidLoad() {
            super.viewDidLoad()
            _ = UIView()
        }
    }

    class Navigation: UINavigationController, PanModalPresentable {
        var panScrollable: UIScrollView? { return nil }
        var longFormHeight: PanModalHeight { return .contentHeight(300) }
    }

    private var window: UIWindow { return UIApplication.shared.delegate!.window!! }
    private var root: UIViewController { return window.rootViewController! }

    override func tearDown() {
        root.dismiss(animated: false)
        wait(0.3)
        super.tearDown()
    }

    private func wait(_ seconds: TimeInterval) {
        RunLoop.current.run(until: Date(timeIntervalSinceNow: seconds))
    }

    private func show(_ modal: PanModalPresentable.LayoutType) {
        root.presentPanModal(modal)
        wait(1.2)
    }

    /// The top edge of the modal on the screen
    private func top(_ modal: UIViewController) -> CGFloat {
        return modal.view.convert(modal.view.bounds, to: window).minY
    }

    private func picture(_ name: String) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        if let folder = ProcessInfo.processInfo.environment["SHOTS"] {
            try? image.pngData()?.write(to: URL(fileURLWithPath: folder).appendingPathComponent(name + ".png"))
        }
        return image
    }

    private func isGreen(_ image: UIImage, _ x: CGFloat, _ y: CGFloat) -> Bool {
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = CGContext(data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.draw(image.cgImage!.cropping(to: CGRect(x: x, y: y, width: 1, height: 1))!,
                     in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return pixel[1] > 200 && pixel[0] < 130 && pixel[2] < 130
    }

    /// 300 points and the safe area are green, and nothing above it
    private func check(_ name: String = #function, line: UInt = #line) {
        let image = picture(name)
        let size = window.bounds.size
        let edge = size.height - 300 - window.safeAreaInsets.bottom
        XCTAssertTrue(isGreen(image, size.width / 2, size.height - 150), "the middle is empty", line: line)
        XCTAssertTrue(isGreen(image, 20, edge + 12), "the top is empty", line: line)
        XCTAssertTrue(isGreen(image, 20, size.height - 3), "the bottom is empty", line: line)
        XCTAssertFalse(isGreen(image, 20, edge - 4), "it is too high", line: line)
    }

    func testPlain() {
        show(Modal())
        check()
    }

    func testViewUsedInInit() {
        show(EarlyModal())
        check()
    }

    func testViewCreatedInViewDidLoad() {
        show(ViewInViewDidLoad())
        check()
    }

    func testNavigationController() {
        let first = Modal()
        show(Navigation(rootViewController: first))
        check()
    }

    func testNavigationControllerWithEarlyView() {
        show(Navigation(rootViewController: EarlyModal()))
        check()
    }

    /// slackhq/PanModal#130
    func testWithoutAnimation() {
        let modal = Modal()
        modal.modalPresentationStyle = .custom
        modal.transitioningDelegate = PanModalPresentationDelegate.default
        root.present(modal, animated: false)
        wait(1)
        check()
    }

    /// slackhq/PanModal#105
    func testIntrinsicHeightStaysTheSame() {
        let modal = Modal()
        modal.height = .intrinsicHeight
        modal.fill()
        show(modal)
        let before = top(modal)
        _ = picture("intrinsic-before")
        modal.panModalSetNeedsLayoutUpdate()
        modal.panModalTransition(to: .shortForm)
        wait(1)
        _ = picture("intrinsic-after")
        XCTAssertEqual(before, top(modal), accuracy: 1)
        XCTAssertEqual(before, window.bounds.height - 200 - window.safeAreaInsets.bottom, accuracy: 1)
        // Measuring must not cause a new layout again and again
        XCTAssertLessThan(modal.layouts, 40)
    }

    /// The drag indicator is above the modal and visible
    func testDragIndicator() {
        show(Modal())
        let image = picture("indicator")
        let edge = window.bounds.height - 300 - window.safeAreaInsets.bottom
        XCTAssertTrue(isGreen(image, window.bounds.width / 2, edge - 10))
        XCTAssertFalse(isGreen(image, window.bounds.width / 2 + 40, edge - 10))
    }

    func testVoiceOverEscape() {
        let modal = Modal()
        show(modal)
        XCTAssertTrue(modal.view.superview!.accessibilityPerformEscape())
        wait(1)
        XCTAssertNil(root.presentedViewController)
    }

    func testVoiceOverEscapeIsNotAllowed() {
        let modal = Modal()
        modal.canDismiss = false
        show(modal)
        XCTAssertFalse(modal.view.superview!.accessibilityPerformEscape())
        XCTAssertNotNil(root.presentedViewController)
    }

    func testPresentedTwice() {
        let modal = Modal()
        show(modal)
        root.dismiss(animated: true)
        wait(1)
        show(modal)
        check()
    }
}
