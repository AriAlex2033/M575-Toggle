import SwiftUI
import AppKit

private enum Palette {
    static let charcoal = Color(white:0.10)
    static let track = Color(white:0.20)
    static let muted = Color(white:0.72)
    static let aqua = Color(red:0.0,green:0.90,blue:0.82)
    static let lime = Color(red:0.47,green:0.88,blue:0.31)
}

private struct SpeedTrack: View {
    let title: String
    let helpText: String
    let value: Int
    let change: (Int) -> Void
    @State private var hovering=false
    @GestureState private var dragPosition: CGFloat?
    @State private var offset: CGFloat?
    @FocusState private var focused:Bool
    private func step(_ amount:Int) {
        let snapped = Scale.value(Scale.position(value))
        change(min(Scale.maximum, max(Scale.minimum, snapped + amount)))
    }
    var body: some View {
        GeometryReader { proxy in
            let travel = max(1,proxy.size.width-16)
            let position = Scale.position(value)
            let x = 8 + travel * (dragPosition ?? position)
            ZStack(alignment:.leading) {
                Capsule().fill(Palette.track).frame(height:5)
                Capsule().fill(Palette.aqua).frame(width:x,height:5)
                Circle().fill(Palette.aqua).frame(width:16,height:16)
                    .overlay(Circle().fill(.black).frame(width:6,height:6))
                    .overlay(Circle().stroke(focused ? .white : .clear,lineWidth:1.2).padding(-3))
                    .scaleEffect(dragPosition != nil || hovering ? 1.12 : 1)
                    .position(x:x,y:proxy.size.height/2)
            }
            .frame(width:proxy.size.width,height:proxy.size.height)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .updating($dragPosition) { event, fraction, _ in
                    fraction = max(0, min(1, (event.location.x - 8 - (offset ?? 0)) / travel))
                }
                .onChanged { event in
                    if offset == nil {
                        let dx = event.startLocation.x - (8 + travel * position)
                        offset = abs(dx) <= 8 ? dx : 0
                    }
                    let n = Scale.value((event.location.x - 8 - (offset ?? 0)) / travel)
                    if n != value { change(n) }
                }
                .onEnded { _ in
                    offset = nil
                    focused = true
                })
            .onChange(of: dragPosition == nil) { ended in if ended { offset = nil } }
            .onHover { hovering=$0 }
        }
        .frame(height:30)
        .focusable().focused($focused)
        .onMoveCommand { direction in
            if direction == .right || direction == .up { step(Scale.step) }
            if direction == .left || direction == .down { step(-Scale.step) }
        }
        .accessibilityElement(children:.ignore)
        .accessibilityLabel(title)
        .accessibilityValue(Text(verbatim: "\(value) DPI"))
        .accessibilityAdjustableAction { step($0 == .increment ? Scale.step : -Scale.step) }
        .help(helpText)
    }
}

private struct ActionStyle: ButtonStyle {
    var primary = false
    var textOnly = false
    @Environment(\.isEnabled) private var enabled
    @State private var hovering=false
    func makeBody(configuration:Configuration) -> some View {
        configuration.label
            .font(.system(size:13,weight:.semibold))
            .lineLimit(1)
            .frame(height:36)
            .foregroundColor(primary ? .black : (hovering ? Palette.aqua : .white))
            .background(primary ? Palette.aqua : (textOnly ? .clear : Palette.charcoal),in:RoundedRectangle(cornerRadius:5))
            .overlay(RoundedRectangle(cornerRadius:5).stroke(textOnly || primary ? .clear : (hovering ? Palette.aqua : Palette.track),lineWidth:1))
            .opacity(!enabled ? 0.43 : (configuration.isPressed ? 0.6 : 1))
            .contentShape(Rectangle())
            .onHover { hovering=$0 }
    }
}

private struct ManualSetup: View {
    @ObservedObject var model: SettingsModel
    @State private var copied = false
    @State private var missing = false
    private func step(_ number: Int, _ key: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(verbatim: String(number)).font(.system(size: 12, weight: .bold))
                .foregroundStyle(.black).frame(width: 20, height: 20)
                .background(Palette.aqua, in: Circle())
            Text(model.t(key)).font(.system(size: 13)).lineSpacing(2).padding(.top, 1)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    var body: some View {
        let file = ActionFile.url
        let path = file.map { ActionFile.pickerPath($0) } ?? ""
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Text(model.t("bindManual")).font(.system(size: 17, weight: .semibold))
                Spacer()
                if let file {
                    Button {
                        NSWorkspace.shared.activateFileViewerSelecting([file])
                    } label: {
                        Label(model.t("revealAction"), systemImage: "folder")
                            .font(.system(size: 12, weight: .medium)).foregroundStyle(Palette.aqua)
                    }.buttonStyle(.plain)
                }
            }
            if !model.map.invalidPaths.isEmpty {
                Label(model.t("invalidPath"), systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 12, weight: .medium)).foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if file != nil {
                step(1, "dynamicPathHint")
                Text(verbatim: path).font(.system(size: 12, design: .monospaced))
                    .textSelection(.enabled).lineLimit(4).truncationMode(.middle)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(11).frame(maxWidth: .infinity, alignment: .leading)
                    .background(.black, in: RoundedRectangle(cornerRadius: 5))
                    .help(path)
                HStack(spacing: 10) {
                    Button {
                        NSPasteboard.general.clearContents()
                        copied = NSPasteboard.general.setString(path, forType: .string)
                    } label: {
                        Text(model.t(copied ? "copied" : "copyPath"))
                            .minimumScaleFactor(0.85).frame(maxWidth: .infinity)
                    }.buttonStyle(ActionStyle(primary: true)).disabled(path.isEmpty)
                    Button {
                        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.logi.optionsplus") {
                            missing = !NSWorkspace.shared.open(url)
                        } else { missing = true }
                    } label: {
                        Text(model.t("openOptions")).frame(maxWidth: .infinity)
                    }.buttonStyle(ActionStyle())
                }
                if missing { Text(model.t("optionsMissing")).foregroundStyle(.orange) }
                step(2, "setupStep")
                step(3, "pasteStep")
            } else {
                Text(model.t("actionMissing")).foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Divider()
            Picker(model.t("display"), selection: $model.manual) {
                Text(model.t("auto")).tag(MouseKey?.none)
                ForEach(MouseKey.allCases, id: \.self) { key in
                    Text(model.t(key.rawValue)).tag(Optional(key))
                }
            }.pickerStyle(.menu)
            Text(model.t("manualNote")).font(.system(size: 12))
                .foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }.frame(width: 414).padding(20).background(Palette.charcoal)
        .foregroundStyle(.white).preferredColorScheme(.dark)
    }
}

private struct ButtonSetup: View {
    @ObservedObject var model: SettingsModel
    @ObservedObject var binding = OptionsBinding.shared
    @Binding var selection: MouseKey
    @State private var manual = false

    var body: some View {
        if manual {
            VStack(spacing: 0) {
                Button { manual = false } label: {
                    Label(model.t("setup"), systemImage: "chevron.left")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(Palette.aqua)
                }.buttonStyle(.plain).padding(.horizontal, 20).padding(.top, 16)
                ManualSetup(model: model)
            }.frame(width:454).background(Palette.charcoal)
        } else {
            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    Text(model.t("bindTitle")).font(.system(size: 17, weight: .semibold))
                    Spacer()
                    Text("Logi Options+").font(.system(size: 12, weight: .medium)).foregroundStyle(Palette.muted)
                }
                HStack(spacing: 8) {
                    ForEach(MouseKey.allCases, id: \.self) { key in
                        let chosen = selection == key
                        let isBound = model.map.active.contains(key)
                        Button {
                            selection = key
                            binding.message = ""; binding.detail = ""
                        } label: {
                            VStack(spacing: 6) {
                                HStack(spacing:5) {
                                    if isBound { Image(systemName:"checkmark.circle.fill").foregroundStyle(Palette.lime) }
                                    Text(model.t(key.rawValue)).font(.system(size: 13, weight:.semibold))
                                }
                                Text(model.t(Diagram(map:model.map, manual:nil).label(key)))
                                    .font(.system(size:12)).foregroundStyle(chosen ? Palette.aqua : Palette.muted)
                            }.lineLimit(1).minimumScaleFactor(0.72).padding(.horizontal,4)
                            .frame(maxWidth:.infinity).frame(height:68)
                            .background(chosen ? Palette.aqua.opacity(0.09) : .black, in: RoundedRectangle(cornerRadius:6))
                            .overlay(RoundedRectangle(cornerRadius:6).stroke(chosen ? Palette.aqua : Palette.track,lineWidth:1.5))
                            .contentShape(Rectangle())
                        }.buttonStyle(.plain).accessibilityAddTraits(chosen ? .isSelected : [])
                    }
                }
                Text(model.t("bindNote")).font(.system(size:13)).lineSpacing(2)
                    .fixedSize(horizontal:false,vertical:true)
                if !binding.message.isEmpty {
                    Text(model.t(binding.message) + binding.detail)
                        .font(.system(size:13,weight:.medium)).lineSpacing(2)
                        .foregroundStyle(binding.working ? Palette.aqua : binding.message=="bindSuccess" ? Palette.lime : .orange)
                        .fixedSize(horizontal:false,vertical:true)
                }
                if binding.message == "bindPermission" {
                    Button { binding.accessibility() } label: {
                        Label(model.t("bindAccess"),systemImage:"accessibility").foregroundStyle(Palette.aqua)
                    }.buttonStyle(.plain)
                }
                HStack {
                    Button { manual = true } label: {
                        Text(model.t("bindManual")).padding(.horizontal, 8)
                    }.buttonStyle(ActionStyle(textOnly:true))
                    Spacer()
                    Button { binding.start(selection, model:model) } label: {
                        Text(model.t(model.map.active.contains(selection) ? "bindEdit" : "bindAction") + " · " + model.t(selection.rawValue))
                            .minimumScaleFactor(0.75).frame(minWidth:158).padding(.horizontal,14)
                    }.buttonStyle(ActionStyle(primary:true))
                }
                Divider()
                Text(model.t("backgroundHint")).font(.system(size:12)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal:false,vertical:true)
            }.disabled(binding.working).frame(width:418).padding(20)
                .background(Palette.charcoal).foregroundStyle(.white).preferredColorScheme(.dark)
        }
    }
}

private struct DeviceView: View {
    @ObservedObject var model:SettingsModel
    // Read the currently installed device artwork at runtime, without copying it into the app.
    static let mouse:NSImage? = {
        let dir=URL(fileURLWithPath:"/Library/Application Support/Logi/LogiOptionsPlus/depots")
        let files=(try? FileManager.default.contentsOfDirectory(at:dir,includingPropertiesForKeys:nil)) ?? []
        for depot in files.sorted(by:{ (Int($0.lastPathComponent) ?? 0) > (Int($1.lastPathComponent) ?? 0) }) {
            let path=depot.appendingPathComponent("m575_for_business/front_ext_1.webp")
            if let image=NSImage(contentsOf:path),image.isValid {return image}
        }
        return nil
    }()
    @State private var showSetup = false
    @State private var selectedKey: MouseKey = .front
    @ObservedObject private var binding = OptionsBinding.shared
    private func marker(_ key: MouseKey, _ x: CGFloat, _ y: CGFloat) -> some View {
        Circle().stroke(model.diagram.highlighted.contains(key) ? Palette.aqua : .white, lineWidth: 2)
            .frame(width: 14, height: 14).position(x: x, y: y).accessibilityHidden(true)
    }
    private func tag(_ key: MouseKey) -> some View {
        let diagram = model.diagram
        let active = diagram.highlighted.contains(key)
        let name = model.t(diagram.label(key))
        return Button {
            if active { model.previewOther() } else { selectedKey = key; binding.message = ""; binding.detail = ""; showSetup = true }
        } label: {
            Text(name).font(.system(size: 15, weight: .regular))
                .lineLimit(1).minimumScaleFactor(0.78)
                .foregroundColor(active ? .black : .white)
                .padding(.horizontal, 16).frame(height: 45)
                .background(active ? Palette.aqua : Palette.charcoal, in: RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(active ? Color.black.opacity(0.15) : Palette.track))
                .shadow(color: .black.opacity(0.32), radius: 9, x: 4, y: 6)
        }.buttonStyle(.plain).disabled(active && !model.valid)
        .accessibilityLabel(model.t(key.rawValue) + " · " + name)
        .help(active ? model.t("previewHelp") : model.t("setup"))
    }
    private var device: some View {
        ZStack {
            if let mouse = Self.mouse {
                Image(nsImage: mouse).resizable().interpolation(.high)
                    .frame(width: 278, height: 372)
                    .shadow(color: .black.opacity(0.75), radius: 19, x: 17, y: 26)
                    .position(x: 266, y: 291).accessibilityHidden(true)
                marker(.front, 194, 146)
                marker(.back, 213, 191)
                marker(.middle, 283, 165)
                tag(.front).frame(width: 210).position(x: 197, y: 96)
                tag(.back).frame(width: 170, alignment: .trailing).position(x: 109, y: 191)
                tag(.middle).frame(width: 200, alignment: .leading).position(x: 402, y: 165)
            } else {
                VStack(spacing: 12) {
                    Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 134, height: 134)
                    ForEach(MouseKey.allCases, id: \.self) { key in
                        HStack {
                            Text(model.t(key.rawValue)).foregroundStyle(Palette.muted)
                            Spacer()
                            tag(key)
                        }.frame(width: 340)
                    }
                }
            }
        }.frame(width: 532, height: 548)

    }
    var body:some View {
        ZStack {
            Palette.charcoal
            device
            VStack(spacing:0) {
                HStack(spacing:9) {
                    Image(nsImage:NSApp.applicationIconImage).resizable().frame(width:29,height:29)
                    Text("M575 Toggle").font(.system(size:16,weight:.semibold))
                    Spacer()
                    Text("ERGO M575").font(.system(size:13,weight:.semibold)).foregroundStyle(Palette.muted)
                }.padding(.top,31).padding(.horizontal,28)
                Spacer()
                HStack {
                    Button {model.refresh()} label:{
                        HStack(spacing:9) {
                            Circle().fill(model.dpi > 0 ? Palette.lime : .orange).frame(width:8,height:8)
                            Text(model.t(model.connection))
                                .font(.system(size:12,weight:.medium)).fixedSize()
                            Rectangle().fill(Palette.track).frame(width:1,height:14)
                            Text(model.dpi>0 ? "\(String(model.dpi)) DPI" : model.t("refresh"))
                                .font(.system(size:13,weight:.semibold)).monospacedDigit()
                                .foregroundStyle(model.dpi>0 ? Palette.lime : .white).fixedSize()
                        }.padding(.horizontal,12).frame(height:38)
                        .background(.black,in:RoundedRectangle(cornerRadius:4))
                        .overlay(RoundedRectangle(cornerRadius:4).stroke(Palette.track))
                    }.buttonStyle(.plain).help(model.t("refreshHelp"))
                    Spacer(minLength: 12)
                    Button {
                        model.updateMap()
                        selectedKey = binding.lastKey ?? MouseKey.allCases.first(where:{ model.map.active.contains($0) }) ?? .front
                        if binding.message == "bindSuccess" { binding.message = ""; binding.detail = "" }
                        showSetup.toggle()
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "computermouse")
                            Text(model.t("setup")).minimumScaleFactor(0.83)
                        }.padding(.horizontal, 12)
                    }.buttonStyle(ActionStyle())
                    .popover(isPresented: $showSetup, arrowEdge: .top) {
                        ButtonSetup(model:model, selection:$selectedKey)
                    }
                }.padding(.horizontal, 30).padding(.bottom, 24)
            }
        }.frame(width: 532, height: 548)
        .onChange(of:binding.working) { working in
            if working { showSetup = false }
            else if NSApp.isActive { showSetup = true }
        }
    }
}

struct Panel:View {
    static let size=NSSize(width:1004,height:548)
    @ObservedObject var model:SettingsModel
    @FocusState private var field:Int?
    private func row(_ i:Int) -> some View {
        let n=model.numbers[i]
        let title = model.t(i == 0 ? "speed1" : "speed2")
        let active = model.dpi == n && model.valid
        return VStack(spacing:11) {
            HStack(alignment:.center,spacing:8) {
                Text(title).font(.system(size:13,weight:.medium)).fixedSize()
                if active {
                    Circle().fill(Palette.lime).frame(width:8,height:8).accessibilityLabel(model.t("active"))
                }
                Spacer(minLength:0)
                HStack(alignment:.firstTextBaseline,spacing:4) {
                    TextField("",text:Binding(get:{model.values[i]},set:{model.edit(i,$0)}))
                        .textFieldStyle(.plain).multilineTextAlignment(.trailing)
                        .font(.system(size:14,weight:.semibold)).monospacedDigit()
                        .frame(width:64).focused($field,equals:i)
                        .onSubmit { field=nil }.accessibilityLabel(title + " DPI")
                    Text("DPI").font(.system(size:13,weight:.semibold)).lineLimit(1)
                        .fixedSize(horizontal:true,vertical:true).frame(width:25,alignment:.trailing)
                }
                .foregroundStyle(Device.valid(n) ? Palette.aqua : Color.orange)
                .frame(width:94,height:23,alignment:.trailing)
                .overlay(alignment:.bottom) { if field == i {Rectangle().fill(Palette.aqua).frame(height:1)} }
                .fixedSize().help(model.t("typeHelp"))
            }.frame(height:23)
            SpeedTrack(title: title, helpText: model.t("dragHelp"), value:n) { x in
                field=nil
                model.edit(i,String(x))
            }
        }
    }

    private var card:some View {
        VStack(spacing:0) {
            HStack(spacing:15) {
                Circle().fill(.black).frame(width:18,height:18)
                    .overlay(Circle().fill(Palette.aqua).frame(width:6,height:6))
                Text(model.t("speedTitle")).font(.system(size:14,weight:.bold)).foregroundStyle(.black)
                Spacer()
            }.padding(.horizontal,16).frame(height:46).background(Palette.aqua)
            VStack(alignment:.leading,spacing:0) {
                Text(model.t(model.diagram.hint))
                    .font(.system(size:14,weight:.regular)).lineLimit(2).minimumScaleFactor(0.9)
                    .fixedSize(horizontal: false, vertical: true).padding(.bottom,14)
                row(0).padding(.bottom,7)
                row(1)
            }.padding(.horizontal,20).padding(.top,20).padding(.bottom,20)
            .background(Palette.charcoal)
        }.clipShape(RoundedRectangle(cornerRadius:8,style:.continuous))
    }
    var body: some View {
        HStack(spacing:0) {
            DeviceView(model:model)
            VStack(spacing:0) {
                HStack {
                    Text(model.t("actions")).font(.system(size:20,weight:.semibold))
                    Spacer()
                    Menu {
                        Picker(model.t("language"), selection: $model.language) {
                            ForEach(Language.allCases, id: \.self) { language in
                                Text(language == .system ? model.t("system") : language.nativeName).tag(language)
                            }
                        }.pickerStyle(.inline).labelsHidden()
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "globe")
                            Text(model.language == .system ? model.t("system") : model.language.nativeName)
                            Image(systemName: "chevron.down").font(.system(size: 10, weight: .semibold))
                        }.font(.system(size: 13, weight: .medium)).fixedSize()
                    }.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
                    .help(model.t("language")).accessibilityLabel(model.t("language"))
                }.padding(.horizontal,32).frame(height:64).background(Palette.charcoal)
                VStack(spacing:0) {
                    card
                    HStack(spacing:12) {
                        ForEach(0..<2,id:\.self) { i in
                            Button { field=nil;model.preview(i) } label: {
                                Text(model.t(i == 0 ? "try1" : "try2")).frame(maxWidth:.infinity)
                            }.buttonStyle(ActionStyle()).disabled(!Device.valid(model.numbers[i]))
                        }
                    }.padding(.top,18)
                    Text(model.t(model.notice))
                        .lineLimit(3).fixedSize(horizontal:false, vertical:true).font(.system(size:12,weight:.medium))
                        .foregroundStyle(!model.valid || !model.warning.isEmpty ? .orange : (model.success.isEmpty ? Palette.muted : Palette.aqua))
                        .frame(maxWidth:.infinity,alignment:.leading).padding(.top,15)
                    Spacer(minLength:10)
                    HStack(spacing:18) {
                        Button(model.t("reset")) {field=nil;model.setDefaults()}.buttonStyle(ActionStyle(textOnly:true))
                        Spacer()
                        Button { NSApp.mainWindow?.performClose(nil) } label: {
                            Text(model.t("close")).frame(width:82)
                        }.buttonStyle(ActionStyle())
                            .help(model.t(model.changed || model.testSlot != nil ? "discard" : "closeWindow") + " (⌘W)")
                        Button { field=nil;model.save() } label:{
                            Text(model.t("save")).frame(width:110)
                        }.buttonStyle(ActionStyle(primary:true)).keyboardShortcut("s",modifiers:.command)
                            .disabled(!model.valid)
                    }
                }.padding(.horizontal,20).padding(.top,20).padding(.bottom,24)
            }.frame(width:472,height:548).background(Color.black.padding(.bottom,-40))
        }
        .frame(width:Self.size.width,height:Self.size.height)
        .background(Palette.charcoal)
        .foregroundStyle(.white)
        .tint(Palette.aqua)
        .preferredColorScheme(.dark)
        .ignoresSafeArea()
        .disabled(model.busy)
        .onAppear { model.refresh() }
    }
}
