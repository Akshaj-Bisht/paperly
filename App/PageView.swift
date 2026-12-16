import PencilKit
import SwiftUI

@MainActor
final class PageCanvas: PKCanvasView {
    private let history = UndoManager()
    override var undoManager: UndoManager? { history }
}

private final class SheetView: UIView {
    var ruled = false

    override func draw(_ rect: CGRect) {
        guard ruled, let context = UIGraphicsGetCurrentContext() else { return }
        context.setStrokeColor(UIColor(red: 217/255, green: 226/255, blue: 224/255, alpha: 1).cgColor)
        context.setLineWidth(0.65)
        for y in stride(from: CGFloat(56), to: bounds.height - 20, by: 24) {
            context.move(to: CGPoint(x: 0, y: y))
            context.addLine(to: CGPoint(x: bounds.width, y: y))
        }
        context.strokePath()
    }
}

final class PageViewport: UIScrollView, UIScrollViewDelegate {
    private let sheet = SheetView()
    private var previousSize = CGSize.zero

    init(canvas: PageCanvas, page: Notebook.Page) {
        super.init(frame: .zero)
        delegate = self
        contentInsetAdjustmentBehavior = .never
        panGestureRecognizer.allowedTouchTypes = [NSNumber(value: UITouch.TouchType.direct.rawValue)]
        sheet.frame = CGRect(x: 0, y: 0, width: page.width, height: page.height)
        sheet.backgroundColor = UIColor(red: 1, green: 254/255, blue: 250/255, alpha: 1)
        sheet.ruled = page.paper == .ruled
        sheet.clipsToBounds = true
        addSubview(sheet)
        canvas.frame = sheet.bounds
        canvas.contentSize = sheet.bounds.size
        canvas.isScrollEnabled = false
        canvas.isOpaque = false
        canvas.backgroundColor = .clear
        canvas.overrideUserInterfaceStyle = .light
        sheet.addSubview(canvas)
        contentSize = sheet.bounds.size
        maximumZoomScale = 6
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.size != previousSize, bounds.width > 32, bounds.height > 32 else { return }
        let wasFitted = previousSize == .zero || abs(zoomScale - minimumZoomScale) < 0.001
        previousSize = bounds.size
        minimumZoomScale = min(3, (bounds.width - 24) / sheet.bounds.width)
        if wasFitted || zoomScale < minimumZoomScale { zoomScale = minimumZoomScale }
        centerSheet()
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? { sheet }
    func scrollViewDidZoom(_ scrollView: UIScrollView) { centerSheet() }

    private func centerSheet() {
        let x = max(12, (bounds.width - contentSize.width) / 2)
        let y = max(12, (bounds.height - contentSize.height) / 2)
        contentInset = UIEdgeInsets(top: y, left: x, bottom: y, right: x)
    }
}

struct PageView: UIViewRepresentable {
    let editor: EditorSession

    func makeUIView(context: Context) -> PageViewport {
        PageViewport(canvas: editor.canvas, page: editor.book.page)
    }

    func updateUIView(_ view: PageViewport, context: Context) {
        view.panGestureRecognizer.minimumNumberOfTouches = editor.finger ? 2 : 1
    }

    static func dismantleUIView(_ view: PageViewport, coordinator: ()) {
        view.delegate = nil
    }
}
