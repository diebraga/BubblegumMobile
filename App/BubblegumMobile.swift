import SwiftUI
import WebKit

@main
struct BubblegumMobile: App {
    var body: some Scene { WindowGroup { Studio() } }
}

struct Studio: View {
    @StateObject private var lesson = Lesson()
    @StateObject private var camera = Camera()
    @Environment(\.scenePhase) private var phase

    @AppStorage("cutout") private var transparent = false
    @AppStorage("size") private var fraction = 0.32
    @AppStorage("left") private var left = 0.96
    @AppStorage("top") private var top = 0.85
    @State private var showSettings = false
    @GestureState private var drag = CGSize.zero

    private func refresh() {
        camera.update(enabled: camera.enabled && phase == .active, transparent: transparent)
    }

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                ZStack(alignment: .topLeading) {
                    LessonView(lesson: lesson)
                    if camera.enabled { preview(geo.size) }
                    if lesson.loading { ProgressView().progressViewStyle(.linear) }
                }
            }
            HStack(spacing: 10) {
                Button { lesson.web.goBack() } label: { Image(systemName: "chevron.left") }
                    .accessibilityLabel("Go back")
                Spacer()
                Text(lesson.host).font(.caption).lineLimit(1).minimumScaleFactor(0.7)
                Spacer()
                Button { camera.enabled.toggle() } label: {
                    Image(systemName: camera.enabled ? "video.fill" : "video.slash")
                        .foregroundStyle(camera.enabled ? Color.mint : Color.primary)
                }.accessibilityLabel(camera.enabled ? "Turn camera off" : "Turn camera on")
                Button { showSettings = true } label: {
                    Image(systemName: "slider.horizontal.3")
                }
                .accessibilityLabel("Camera and page settings")
            }
            .buttonStyle(ControlStyle())
            .padding(.horizontal, 8)
            .background(.bar)
        }
        .sheet(isPresented: $showSettings) {
            NavigationStack {
                Form {
                    Section("Camera") {
                        Button { transparent.toggle() } label: {
                            Toggle("Transparent background", isOn: .constant(transparent))
                                .allowsHitTesting(false)
                                .frame(minHeight: 52)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityRepresentation {
                            Toggle("Transparent background", isOn: $transparent)
                        }
                    }
                    Section("Camera size") {
                        choice("Small", fraction == 0.24) { fraction = 0.24 }
                        choice("Medium", fraction == 0.32) { fraction = 0.32 }
                        choice("Large", fraction == 0.44) { fraction = 0.44 }
                    }
                    Section("Camera position") {
                        choice("Top left", left == 0.03 && top == 0.02) { left = 0.03; top = 0.02 }
                        choice("Top right", left == 0.97 && top == 0.02) { left = 0.97; top = 0.02 }
                        choice("Bottom left", left == 0.03 && top == 0.98) { left = 0.03; top = 0.98 }
                        choice("Bottom right", left == 0.97 && top == 0.98) { left = 0.97; top = 0.98 }
                    }
                    Section("Page") {
                        Button("Reload") { showSettings = false; lesson.web.reload() }
                        Button("Open Learn") { showSettings = false; lesson.home() }
                    }
                }
                .environment(\.defaultMinListRowHeight, 60)
                .navigationTitle("Settings")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { showSettings = false }
                    }
                }
            }
        }
        .onChange(of: camera.enabled) { refresh() }
        .onChange(of: transparent) { refresh() }
        .onChange(of: phase) { refresh() }
        .onReceive(camera.$error) { error in
            if let error { camera.enabled = false; lesson.message = error }
        }
        .alert("Bubblegum", isPresented: Binding(get: { lesson.message != nil },
                                                 set: { if !$0 { lesson.message = nil } })) {
            Button("OK") { lesson.message = nil }
        } message: { Text(lesson.message ?? "") }
    }

    private func choice(_ title: String, _ selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                if selected { Image(systemName: "checkmark").foregroundStyle(.tint) }
            }
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func preview(_ size: CGSize) -> some View {
        let side = min(size.width * fraction, size.height)
        let x = left * (size.width - side)
        let y = top * (size.height - side)
        let p = Policy.clamp(CGPoint(x: x + drag.width, y: y + drag.height), size: size, side: side)
        return ZStack {
            if let frame = camera.image {
                Image(decorative: frame, scale: 1).resizable().scaledToFill()
            } else {
                ProgressView().padding().background(.regularMaterial, in: Circle())
            }
            if camera.fallback { Text("Standard").font(.caption).padding(4).background(.regularMaterial) }
        }
        .frame(width: side, height: side)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .contentShape(Rectangle())
        .gesture(DragGesture(coordinateSpace: .global)
            .updating($drag) { value, state, _ in state = value.translation }
            .onEnded { value in
                let end = Policy.clamp(CGPoint(x: x + value.translation.width, y: y + value.translation.height),
                                       size: size, side: side)
                left = end.x / max(1, size.width - side)
                top = end.y / max(1, size.height - side)
            })
        .offset(x: p.x, y: p.y)
    }
}

struct ControlStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title2)
            .frame(width: 56, height: 56)
            .background(.primary.opacity(configuration.isPressed ? 0.2 : 0.07),
                        in: RoundedRectangle(cornerRadius: 16))
            .contentShape(Rectangle())
            .padding(.vertical, 4)
    }
}
