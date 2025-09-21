import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct ContentView: View {
    @StateObject private var calendarService = CalendarService()
    @State private var showingDocumentPicker = false
    @State private var showingTutorial = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var importSuccess = false
    @State private var usedCalendarName = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Spacer()

                VStack(spacing: 20) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)

                    Text("AutoFocus")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("智能课程专注模式")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }

                VStack(spacing: 16) {
                    Text("导入您的课程表，AutoFocus 将帮助您:")
                        .font(.headline)
                        .multilineTextAlignment(.center)

                    VStack(alignment: .leading, spacing: 8) {
                        Label("自动创建专门的课程日历", systemImage: "calendar.badge.plus")
                        Label("配置基于日历的自动化规则", systemImage: "gearshape.2")
                        Label("在上课时自动开启专注模式", systemImage: "moon.zzz")
                        Label("下课后自动关闭专注模式", systemImage: "sun.max")
                    }
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                }
                .padding(.horizontal)

                Spacer()

                VStack(spacing: 16) {
                    Button(action: importSchedule) {
                        HStack {
                            Image(systemName: "square.and.arrow.down")
                            Text("导入课程表 (.ics)")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                    }

                    if importSuccess {
                        Button(action: { showingTutorial = true }) {
                            HStack {
                                Image(systemName: "questionmark.circle")
                                Text("设置快捷指令自动化")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(12)
                        }
                    }

                    if calendarService.isProcessing {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("正在导入课程...")
                        }
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding()
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingDocumentPicker) {
            DocumentPicker { result in
                handleDocumentPickerResult(result)
            }
        }
        .sheet(isPresented: $showingTutorial) {
            TutorialView(calendarName: usedCalendarName)
        }
        .alert("提示", isPresented: $showingAlert) {
            Button("确定", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
        .onChange(of: calendarService.lastError) { error in
            if let error = error {
                alertMessage = error
                showingAlert = true
            }
        }
    }

    private func importSchedule() {
        switch calendarService.authorizationStatus {
        case .notDetermined:
            requestPermissionAndImport()
        case .authorized, .fullAccess:
            showingDocumentPicker = true
        case .writeOnly:
            showingDocumentPicker = true
        case .denied, .restricted:
            alertMessage = "需要日历权限才能导入课程表。请在设置中允许 AutoFocus 访问日历。"
            showingAlert = true
        @unknown default:
            alertMessage = "无法获取日历权限状态"
            showingAlert = true
        }
    }

    private func requestPermissionAndImport() {
        Task {
            let granted = await calendarService.requestCalendarAccess()
            await MainActor.run {
                if granted {
                    showingDocumentPicker = true
                } else {
                    alertMessage = "需要日历权限才能导入课程表。请在设置中允许 AutoFocus 访问日历。"
                    showingAlert = true
                }
            }
        }
    }

    private func handleDocumentPickerResult(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            importICSFile(from: url)
        case .failure(let error):
            alertMessage = "文件选择失败: \(error.localizedDescription)"
            showingAlert = true
        }
    }

    private func importICSFile(from url: URL) {
        do {
            let data = try Data(contentsOf: url)
            let courseEvents = ICSParser.parse(data: data)

            if courseEvents.isEmpty {
                alertMessage = "未能从文件中解析出有效的课程信息"
                showingAlert = true
                return
            }

            Task {
                let result = await calendarService.importCourseEvents(courseEvents)
                await MainActor.run {
                    if result.success {
                        importSuccess = true
                        usedCalendarName = result.calendarName
                        alertMessage = "成功导入 \(courseEvents.count) 个课程到「\(result.calendarName)」日历"
                        showingAlert = true
                    }
                }
            }
        } catch {
            alertMessage = "读取文件失败: \(error.localizedDescription)"
            showingAlert = true
        }
    }
}

struct DocumentPicker: UIViewControllerRepresentable {
    let onCompletion: (Result<URL, Error>) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType("com.apple.ical.ics")!])
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPicker

        init(_ parent: DocumentPicker) {
            self.parent = parent
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }

            if url.startAccessingSecurityScopedResource() {
                defer { url.stopAccessingSecurityScopedResource() }
                parent.onCompletion(.success(url))
            } else {
                parent.onCompletion(.failure(NSError(domain: "DocumentPicker", code: 1, userInfo: [NSLocalizedDescriptionKey: "无法访问选择的文件"])))
            }
        }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            parent.onCompletion(.failure(NSError(domain: "DocumentPicker", code: 0, userInfo: [NSLocalizedDescriptionKey: "用户取消选择"])))
        }
    }
}

#Preview {
    ContentView()
}