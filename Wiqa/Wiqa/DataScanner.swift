// Adapted from Simon Ng's LiveTextDemo.
import SwiftUI
import VisionKit

struct DataScanner: UIViewControllerRepresentable {
    let capture: (String?) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(capture) }

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.text()], qualityLevel: .accurate,
            recognizesMultipleItems: true, isHighlightingEnabled: true)
        scanner.delegate = context.coordinator
        DispatchQueue.main.async {
            do { try scanner.startScanning() }
            catch { context.coordinator.finish(nil) }
        }
        return scanner
    }

    func updateUIViewController(_ controller: DataScannerViewController, context: Context) {}

    static func dismantleUIViewController(_ controller: DataScannerViewController, coordinator: Coordinator) {
        controller.stopScanning()
        controller.delegate = nil
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        private var capture: ((String?) -> Void)?
        init(_ capture: @escaping (String?) -> Void) { self.capture = capture }

        func finish(_ text: String?) {
            let callback = capture
            capture = nil
            callback?(text)
        }

        func dataScanner(_ scanner: DataScannerViewController, didTapOn item: RecognizedItem) {
            if case .text(let text) = item { finish(text.transcript) }
        }

        func dataScanner(_ scanner: DataScannerViewController, becameUnavailableWithError error: DataScannerViewController.ScanningUnavailable) {
            finish(nil)
        }
    }
}
