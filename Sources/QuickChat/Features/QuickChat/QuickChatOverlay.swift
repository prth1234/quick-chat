import AppKit

/// Thin, unobtrusive drag strip pinned to the top edge of the panel so the window stays
/// draggable without a title bar or wasted vertical space. Double-clicking toggles maximize,
/// and hovering reveals subtle zoom in/out buttons.
final class TopDragOverlay: NSView {
    var onZoomIn: (() -> Void)?
    var onZoomOut: (() -> Void)?

    private let pill = PassThroughView()
    private let zoomOutButton = HoverControlButton(symbol: "minus", accessibilityLabel: "Zoom Out (⌘-)")
    private let zoomInButton = HoverControlButton(symbol: "plus", accessibilityLabel: "Zoom In (⌘+)")
    private var trackingArea: NSTrackingArea?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        translatesAutoresizingMaskIntoConstraints = false

        pill.translatesAutoresizingMaskIntoConstraints = false
        pill.wantsLayer = true
        pill.layer?.cornerRadius = 1.75
        pill.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.18).cgColor
        addSubview(pill)

        zoomOutButton.alphaValue = 0
        zoomInButton.alphaValue = 0
        zoomOutButton.target = self
        zoomOutButton.action = #selector(zoomOutClicked)
        zoomInButton.target = self
        zoomInButton.action = #selector(zoomInClicked)
        addSubview(zoomOutButton)
        addSubview(zoomInButton)

        NSLayoutConstraint.activate([
            pill.centerXAnchor.constraint(equalTo: centerXAnchor),
            pill.topAnchor.constraint(equalTo: topAnchor, constant: 5),
            pill.widthAnchor.constraint(equalToConstant: 36),
            pill.heightAnchor.constraint(equalToConstant: 3.5),

            zoomOutButton.trailingAnchor.constraint(equalTo: pill.leadingAnchor, constant: -10),
            zoomOutButton.centerYAnchor.constraint(equalTo: pill.centerYAnchor),
            zoomOutButton.widthAnchor.constraint(equalToConstant: 16),
            zoomOutButton.heightAnchor.constraint(equalToConstant: 14),

            zoomInButton.leadingAnchor.constraint(equalTo: pill.trailingAnchor, constant: 10),
            zoomInButton.centerYAnchor.constraint(equalTo: pill.centerYAnchor),
            zoomInButton.widthAnchor.constraint(equalToConstant: 16),
            zoomInButton.heightAnchor.constraint(equalToConstant: 14),
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override var mouseDownCanMoveWindow: Bool { true }

    @objc private func zoomOutClicked() { onZoomOut?() }
    @objc private func zoomInClicked() { onZoomIn?() }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea { removeTrackingArea(trackingArea) }
        let area = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways], owner: self)
        addTrackingArea(area)
        trackingArea = area
    }

    override func mouseEntered(with event: NSEvent) {
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.15
            pill.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.45).cgColor
            zoomOutButton.animator().alphaValue = 1
            zoomInButton.animator().alphaValue = 1
        }
    }

    override func mouseExited(with event: NSEvent) {
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.2
            pill.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.18).cgColor
            zoomOutButton.animator().alphaValue = 0
            zoomInButton.animator().alphaValue = 0
        }
    }

    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2, let panel = window as? QuickChatPanel {
            panel.titleBarDoubleClicked(event)
            return
        }
        window?.performDrag(with: event)
    }
}

private final class PassThroughView: NSView {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

private final class HoverControlButton: NSButton {
    init(symbol: String, accessibilityLabel: String) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        isBordered = false
        bezelStyle = .regularSquare
        image = NSImage(systemSymbolName: symbol, accessibilityDescription: accessibilityLabel)?
            .withSymbolConfiguration(.init(pointSize: 9.5, weight: .semibold))
        contentTintColor = NSColor.white.withAlphaComponent(0.72)
        toolTip = accessibilityLabel
        wantsLayer = true
        layer?.cornerRadius = 5
        layer?.backgroundColor = NSColor.white.withAlphaComponent(0.10).cgColor
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }
}

/// Sleek translucent HUD pill that briefly displays the current zoom level when zooming.
final class ZoomHUDView: NSView {
    private let label = NSTextField(labelWithString: "100%")
    private var hideWorkItem: DispatchWorkItem?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        translatesAutoresizingMaskIntoConstraints = false
        wantsLayer = true
        alphaValue = 0
        isHidden = true

        layer?.cornerRadius = 12
        layer?.backgroundColor = NSColor(white: 0.1, alpha: 0.88).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.white.withAlphaComponent(0.14).cgColor

        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        label.textColor = .white.withAlphaComponent(0.92)
        label.alignment = .center
        addSubview(label)

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            label.topAnchor.constraint(equalTo: topAnchor, constant: 5),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -5),
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    func show(zoomPercent: Int) {
        hideWorkItem?.cancel()
        label.stringValue = "\(zoomPercent)%"
        isHidden = false
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.12
            animator().alphaValue = 1
        }
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            NSAnimationContext.runAnimationGroup({ ctx in
                ctx.duration = 0.25
                self.animator().alphaValue = 0
            }, completionHandler: {
                MainActor.assumeIsolated {
                    if self.alphaValue == 0 { self.isHidden = true }
                }
            })
        }
        hideWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: work)
    }
}
