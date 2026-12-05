import SwiftUI
import AppKit

/// A local reading surface: Return adds a paragraph and never submits to AI.
private final class ScriptTextView: NSTextView {
    override var mouseDownCanMoveWindow: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseDown(with event: NSEvent) {
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil); window?.makeFirstResponder(self)
        super.mouseDown(with: event)
    }
}
private struct ScriptEditor: NSViewRepresentable {
    @Binding var text: String
    var fontSize: Double
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSScrollView(); scroll.drawsBackground = false
        scroll.hasVerticalScroller = false; scroll.hasHorizontalScroller = false
        let view = ScriptTextView(frame: .zero)
        view.isRichText = false; view.importsGraphics = false; view.allowsUndo = true
        view.drawsBackground = false; view.textColor = .white
        view.insertionPointColor = NSColor(red: 0.64, green: 0.93, blue: 0.84, alpha: 1)
        view.textContainerInset = NSSize(width: 10, height: 10)
        view.isVerticallyResizable = true; view.isHorizontallyResizable = false
        view.autoresizingMask = [.width]; view.textContainer?.widthTracksTextView = true
        view.textContainer?.containerSize = NSSize(width: 600, height: CGFloat.greatestFiniteMagnitude)
        view.delegate = context.coordinator; view.setAccessibilityLabel("Presentation script")
        scroll.documentView = view; return scroll
    }
    func updateNSView(_ scroll: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let view = scroll.documentView as? NSTextView else { return }
        if view.string != text, !view.hasMarkedText() { view.string = text }
        let size = CGFloat(fontSize)
        if view.font?.pointSize != size {
            let selected = view.selectedRange(), origin = scroll.contentView.bounds.origin
            view.font = .systemFont(ofSize: size, weight: .medium)
            let paragraph = NSMutableParagraphStyle(); paragraph.lineSpacing = 9; paragraph.paragraphSpacing = 14
            view.defaultParagraphStyle = paragraph
            view.textStorage?.addAttribute(.paragraphStyle, value: paragraph, range: NSRange(location: 0, length: view.string.utf16.count))
            view.setSelectedRange(selected); scroll.contentView.scroll(to: origin)
        }
    }
    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: ScriptEditor
        init(_ parent: ScriptEditor) { self.parent = parent }
        func textDidChange(_ notification: Notification) {
            if let view = notification.object as? NSTextView { parent.text = view.string }
        }
    }
}
struct PresentationScriptView: View {
    @ObservedObject var model: AppModel
    var close: () -> Void
    @ViewState private var saveTask: Task<Void, Never>?
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Menu { ForEach(AssistantMode.allCases) { mode in Button(mode.rawValue) { model.selectMode(mode) } } } label: {
                    Label("Presentation Script", systemImage: "text.alignleft").font(.system(size: 12, weight: .medium))
                }.menuStyle(.borderlessButton).menuIndicator(.visible).fixedSize()
                Spacer()
                Button { model.toggleHiddenMode() } label: { Image(systemName: model.config.captureProtection ? "eye.slash" : "eye") }.buttonStyle(IconPress()).accessibilityLabel("Toggle hidden mode")
                Button(action: close) { Image(systemName: "xmark") }.buttonStyle(IconPress()).accessibilityLabel("Hide assistant")
            }.padding(.horizontal, 16).frame(height: 48)
            Rectangle().fill(Ink.line).frame(height: 1)
            ZStack(alignment: .topLeading) {
                if model.config.presentation.script.isEmpty { Text("Paste your presentation script here…\nRead, scroll and edit at your own pace.").font(.system(size: 18)).foregroundStyle(Ink.muted).padding(22).allowsHitTesting(false) }
                ScriptEditor(text: $model.config.presentation.script, fontSize: model.config.presentation.readingFontSize).padding(.horizontal, 10)
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
            HStack(spacing: 8) {
                Text("SCRIPT · SAVED ON THIS DEVICE").font(.system(size: 9, weight: .medium)).tracking(1).foregroundStyle(Ink.muted)
                Spacer()
                Button { model.config.presentation.fontSize = max(14, model.config.presentation.readingFontSize - 2) } label: { Image(systemName: "textformat.size.smaller") }.buttonStyle(IconPress()).disabled(model.config.presentation.readingFontSize <= 14).accessibilityLabel("Smaller script text")
                Text("\(Int(model.config.presentation.readingFontSize))").font(.system(size: 10)).monospacedDigit().foregroundStyle(Ink.muted).frame(width: 20)
                Button { model.config.presentation.fontSize = min(40, model.config.presentation.readingFontSize + 2) } label: { Image(systemName: "textformat.size.larger") }.buttonStyle(IconPress()).disabled(model.config.presentation.readingFontSize >= 40).accessibilityLabel("Larger script text")
            }.padding(.horizontal, 16).frame(height: 44)
        }.background(Ink.background.opacity(max(0.94, model.config.overlayOpacity)))
            .onChange(of: model.config.presentation.script) { _, _ in scheduleSave() }
            .onChange(of: model.config.presentation.fontSize) { _, _ in scheduleSave() }
            .onDisappear { saveTask?.cancel(); model.saveConfig() }
    }
    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { try? await Task.sleep(nanoseconds: 350_000_000); guard !Task.isCancelled else { return }; model.saveConfig() }
    }
}
