import SwiftUI

// iOS 15 fallback: `topBarLeading`/`topBarTrailing` require iOS 16, so
// resolve the placement at runtime and fall back to the deprecated
// navigation-bar placements on iOS 15.
#if os(iOS)
    var ToolbarLeading: ToolbarItemPlacement {
        if #available(iOS 16.0, *) {
            return .topBarLeading
        }
        return .navigationBarLeading
    }
    var ToolbarTrailing: ToolbarItemPlacement {
        if #available(iOS 16.0, *) {
            return .topBarTrailing
        }
        return .navigationBarTrailing
    }
#else
    let ToolbarLeading = ToolbarItemPlacement.navigation
    let ToolbarTrailing = ToolbarItemPlacement.primaryAction
#endif

extension View {
    func decimalKeyboardType() -> some View {
#if os(iOS)
        return self.keyboardType(.decimalPad)
#else
        return self
#endif
    }
    
    func numberKeyboardType() -> some View {
#if os(iOS)
        return self.keyboardType(.numberPad)
#else
        return self
#endif
    }
    
    func adaptiveNavigationBarTitleInline() -> some View {
#if os(iOS)
        return self.navigationBarTitleDisplayMode(.inline)
#else
        return self
#endif
    }
    
    /// `textInputAutocapitalization` requires iOS 16; on iOS 15 the
    /// unguarded modifier also makes alert text fields disappear, because
    /// the alert builder does not recognise the wrapped field.
    @ViewBuilder
    func adaptiveNoTextInputAutocapitalization() -> some View {
#if os(iOS)
        if #available(iOS 16.0, *) {
            self.textInputAutocapitalization(.never)
        } else {
            self.autocapitalization(.none)
        }
#else
        self
#endif
    }

    /// `formStyle(.grouped)` requires iOS 16 / macOS 13. On iOS 15 a `Form`
    /// already renders with the grouped appearance, so this is a no-op there.
    @ViewBuilder
    func adaptiveGroupedFormStyle() -> some View {
        if #available(iOS 16.0, macOS 13.0, *) {
            self.formStyle(.grouped)
        } else {
            self
        }
    }

    /// `scrollDismissesKeyboard` requires iOS 16 / macOS 13; no-op on iOS 15.
    @ViewBuilder
    func adaptiveScrollDismissesKeyboard() -> some View {
        if #available(iOS 16.0, macOS 13.0, *) {
            self.scrollDismissesKeyboard(.immediately)
        } else {
            self
        }
    }

    @ViewBuilder
    func adaptiveToolbarLabelStyle(padding: CGFloat) -> some View {
        if #available(iOS 27.1, macOS 27.1, *) {
            modifier(VerticalBarAwareLabelStyle(padding: padding))
        } else {
            self.labelStyle(.titleAndIcon).padding(padding)
        }
    }
}

@available(iOS 27.1, macOS 27.1, *)
private struct VerticalBarAwareLabelStyle: ViewModifier {
    @Environment(\.toolbarVerticalEdge) private var toolbarVerticalEdge
    let padding: CGFloat

    func body(content: Content) -> some View {
        if toolbarVerticalEdge != nil {
            content.labelStyle(.iconOnly)
        } else {
            content.labelStyle(.titleAndIcon).padding(padding)
        }
    }
}

extension ToolbarContent {
    /// Prefers placing the item in the vertical bar (e.g. on iPhone Duo) when one is present.
    func adaptiveVerticalPreferred() -> some ToolbarContent {
#if os(iOS)
        // Not a @ToolbarContentBuilder conditional: _ConditionalContent's
        // ToolbarContent conformance requires iOS 16.
        if #available(iOS 27.1, *) {
            return self.axisBehavior(.verticalPreferred)
        } else {
            return self
        }
#else
        return self
#endif
    }
}


// MARK: - iOS 15 fallback shims
//
// The deployment target is iOS 15 (macOS stays at 13, which already has
// every API used below). Each shim keeps the native iOS 16+ / macOS 13+
// implementation and only degrades on iOS 15.

/// `NavigationStack` requires iOS 16 / macOS 13. On iOS 15 this falls back
/// to a stack-styled `NavigationView`.
struct AdaptiveNavigationStack<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        if #available(iOS 16.0, macOS 13.0, *) {
            NavigationStack {
                content
            }
        } else {
            NavigationView {
                content
            }
            .navigationViewStyle(.stack)
        }
    }
}

/// `LabeledContent` requires iOS 16 / macOS 13. On iOS 15 this renders the
/// label and content in an `HStack` with a spacer, which matches the form
/// row layout closely enough (values lose the form alignment guide).
struct AdaptiveLabeledContent<Label: View, Content: View>: View {
    private let label: Label
    private let content: Content

    init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.content = content()
        self.label = label()
    }

    var body: some View {
        if #available(iOS 16.0, macOS 13.0, *) {
            LabeledContent {
                content
            } label: {
                label
            }
        } else {
            HStack {
                label
                Spacer()
                content
            }
        }
    }
}

extension AdaptiveLabeledContent where Label == Text {
    init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.init(content: content) {
            Text(titleKey)
        }
    }
}

extension AdaptiveLabeledContent where Label == Text, Content == AnyView {
    init(_ titleKey: LocalizedStringKey, value: String) {
        self.init {
            AnyView(
                Text(value)
                    .foregroundStyle(.secondary)
            )
        } label: {
            Text(titleKey)
        }
    }
}

/// A pane-selection row. On iOS 16+ this is the value-based `NavigationLink`
/// that drives `List(selection:)`; on iOS 15 it is a button that sets the
/// selection directly, and `AdaptiveNavigation` pushes the secondary column
/// through a hidden `isActive` link (compact width) or shows it beside the
/// primary column (regular width).
struct AdaptivePaneLink<Pane: Hashable>: View {
    let titleKey: LocalizedStringKey
    let pane: Pane
    @Binding var selection: Pane?
#if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
#endif

    var body: some View {
        if #available(iOS 16.0, macOS 13.0, *) {
            NavigationLink(titleKey, value: pane)
        } else {
            Button {
                selection = pane
            } label: {
                HStack {
                    Text(titleKey)
                    Spacer()
#if os(iOS)
                    if sizeClass == .compact {
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
#endif
                }
                .contentShape(Rectangle())
            }
            .foregroundStyle(.primary)
        }
    }
}

/// Multi-line `TextField(axis: .vertical)` requires iOS 16 / macOS 13.
/// On iOS 15 this degrades to a single-line field; the text still scrolls
/// horizontally while editing.
struct AdaptiveMultilineTextField: View {
    let titleKey: LocalizedStringKey
    @Binding var text: String
    var prompt: Text?
    /// Mirrors the `lineLimit(2...4)` some call sites applied on iOS 16+.
    var limitsLines = false

    var body: some View {
        if #available(iOS 16.0, macOS 13.0, *) {
            if limitsLines {
                TextField(titleKey, text: $text, prompt: prompt, axis: .vertical)
                    .lineLimit(2...4)
            } else {
                TextField(titleKey, text: $text, prompt: prompt, axis: .vertical)
            }
        } else {
            TextField(titleKey, text: $text, prompt: prompt)
        }
    }
}

extension Font {
    /// `Font.monospaced()` requires iOS 16 / macOS 13; the system font with
    /// a monospaced design is the equivalent on every supported version.
    static func adaptiveMonospaced(_ style: Font.TextStyle) -> Font {
        .system(style, design: .monospaced)
    }
}
