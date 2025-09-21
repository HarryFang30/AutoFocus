import SwiftUI
import UIKit

struct TutorialView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var currentStep = 0
    let calendarName: String

    private var steps: [TutorialStep] {
        [
        TutorialStep(
            title: "创建学习专注模式",
            description: "首先创建您的专属学习专注模式",
            systemImage: "brain.head.profile",
            instructions: "1. 打开「设置」App\n2. 滚动找到「专注模式」\n3. 点击右上角「+」号\n4. 选择「自定」\n5. 输入名称「Study」或「学习」\n6. 选择图标和颜色\n7. 点击「完成」"
        ),
        TutorialStep(
            title: "配置学习专注模式",
            description: "设置专注模式的详细配置",
            systemImage: "gearshape.2",
            instructions: "1. 在专注模式列表中点击您刚创建的「Study」模式\n2. 设置允许通知的应用（建议仅保留重要应用）\n3. 设置允许通话的联系人\n4. 开启「锁定屏幕」的暗化效果\n5. 点击「完成」"
        ),
        TutorialStep(
            title: "打开快捷指令 App",
            description: "准备设置自动化",
            systemImage: "shortcuts",
            instructions: "在您的 iPhone 上找到并打开「快捷指令」应用\n\n如果您的设备上没有快捷指令 App，请从 App Store 下载"
        ),
        TutorialStep(
            title: "创建第一条自动化",
            description: "设置上课时自动开启学习模式",
            systemImage: "plus.circle",
            instructions: "1. 点击「自动化」标签\n2. 点击右上角的「+」号\n3. 选择「创建个人自动化」"
        ),
        TutorialStep(
            title: "选择触发条件",
            description: "当课程开始时触发",
            systemImage: "calendar",
            instructions: "1. 滚动找到并点击「日历」\n2. 选择「当日程开始时」\n3. 点击「日历」选择「\(calendarName)」\n4. 点击「下一步」"
        ),
        TutorialStep(
            title: "添加专注模式操作",
            description: "设置开启学习专注模式的动作",
            systemImage: "moon.zzz",
            instructions: "1. 点击「添加操作」\n2. 搜索并选择「设定专注模式」\n3. 点击「专注模式」选择您创建的「Study」或「学习」模式\n4. 确保设置为「打开」\n5. 点击「下一步」"
        ),
        TutorialStep(
            title: "完成第一条自动化",
            description: "确认设置并保存",
            systemImage: "checkmark.circle",
            instructions: "1. 关闭「运行前询问」开关（重要！）\n2. 点击「完成」保存自动化"
        ),
        TutorialStep(
            title: "创建第二条自动化",
            description: "设置下课时自动关闭学习模式",
            systemImage: "plus.circle.fill",
            instructions: "重复步骤 4-7，但有以下不同：\n• 步骤 5：选择「当日程结束时」，日历选择「\(calendarName)」\n• 步骤 6：将专注模式设置为「关闭」\n\n这样下课后会自动退出学习模式"
        ),
        TutorialStep(
            title: "完成设置！",
            description: "您的自动学习专注模式已配置完成",
            systemImage: "party.popper",
            instructions: "🎉 现在当您的课程开始时，iPhone 会自动进入您的「Study」专注模式；课程结束时会自动退出。\n\n享受专注学习的时光！您可以随时在设置中调整专注模式的具体配置。"
        )
        ]
    }

    var body: some View {
        NavigationView {
            VStack {
                ProgressView(value: Double(currentStep + 1), total: Double(steps.count))
                    .progressViewStyle(LinearProgressViewStyle())
                    .padding()

                ScrollView {
                    VStack(spacing: 24) {
                        Image(systemName: steps[currentStep].systemImage)
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                            .padding(.top)

                        VStack(spacing: 16) {
                            Text(steps[currentStep].title)
                                .font(.title)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.center)

                            Text(steps[currentStep].description)
                                .font(.headline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)

                            Text(steps[currentStep].instructions)
                                .font(.body)
                                .multilineTextAlignment(.leading)
                                .padding(.horizontal)
                                .padding(.vertical, 12)
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                        }

                        if currentStep == 0 {
                            Button(action: openSettings) {
                                HStack {
                                    Image(systemName: "arrow.up.right.square")
                                    Text("打开设置 App")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(8)
                            }
                        } else if currentStep == 2 {
                            Button(action: openShortcuts) {
                                HStack {
                                    Image(systemName: "arrow.up.right.square")
                                    Text("打开快捷指令 App")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(8)
                            }
                        }

                        Spacer(minLength: 100)
                    }
                    .padding()
                }

                HStack {
                    if currentStep > 0 {
                        Button("上一步") {
                            withAnimation {
                                currentStep -= 1
                            }
                        }
                        .font(.headline)
                        .foregroundColor(.blue)
                    }

                    Spacer()

                    if currentStep < steps.count - 1 {
                        Button("下一步") {
                            withAnimation {
                                currentStep += 1
                            }
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.blue)
                        .cornerRadius(8)
                    } else {
                        Button("完成") {
                            presentationMode.wrappedValue.dismiss()
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.green)
                        .cornerRadius(8)
                    }
                }
                .padding()
            }
            .navigationTitle("设置自动化")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("关闭") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }

    private func openShortcuts() {
        if let url = URL(string: "shortcuts://") {
            UIApplication.shared.open(url)
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

struct TutorialStep {
    let title: String
    let description: String
    let systemImage: String
    let instructions: String
}

#Preview {
    TutorialView(calendarName: "我的课程表")
}