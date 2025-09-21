# AutoFocus - iOS 课程专注模式 App

AutoFocus 是一款小巧的 iOS 应用，帮助学生通过自动化的专注模式提升学习效率。该应用可以导入 .ics 格式的课程表，并引导用户设置 iOS 快捷指令自动化，实现上课时自动开启专注模式、下课后自动关闭的功能。

## 功能特点

- 📅 **课程表导入**: 支持导入标准 .ics 格式的日历文件
- 🧠 **智能专注**: 基于课程时间自动控制自定义学习专注模式
- 🎯 **自定义专注**: 完整支持用户创建和配置"Study"等个性化专注模式
- 📱 **原生集成**: 完全基于 iOS 原生框架，稳定可靠
- 🔒 **隐私保护**: 所有数据都存储在用户设备本地
- 📚 **简单易用**: 一次性配置工具，无需持续后台运行

## 技术架构

### 核心技术选型

| 功能模块 | 选用技术 | 说明 |
|---------|----------|------|
| 应用开发 | Swift + SwiftUI | 苹果官方推荐的现代化 UI 框架 |
| 日历处理 | EventKit Framework | 原生日历访问和管理框架 |
| 文件导入 | UIDocumentPicker | 系统文件选择器 |
| 自动化核心 | iOS 快捷指令 | 基于日历事件的个人自动化 |

### 项目结构

```
AutoFocus/
├── AutoFocus.xcodeproj/           # Xcode 项目文件
├── AutoFocus/                     # 源代码目录
│   ├── AutoFocusApp.swift        # 应用入口点
│   ├── ContentView.swift         # 主界面视图
│   ├── TutorialView.swift        # 教程引导界面
│   ├── CalendarService.swift     # EventKit 日历服务
│   ├── ICSParser.swift           # ICS 文件解析器
│   ├── Info.plist               # 应用配置和权限
│   └── Assets.xcassets/         # 应用资源文件
├── CLAUDE.md                     # 项目技术规划文档
└── README.md                     # 项目说明文档
```

## 工作流程

### 1. 用户体验流程

1. **启动应用**: 显示简洁的欢迎界面和功能介绍
2. **权限请求**: 请求日历访问权限（NSCalendarsUsageDescription）
3. **文件导入**: 使用 UIDocumentPicker 选择 .ics 文件
4. **解析处理**: ICSParser 解析课程信息（时间、名称、重复规则）
5. **创建日历**: CalendarService 创建专门的"我的课程表"日历
6. **导入事件**: 将所有课程作为 EKEvent 添加到专用日历
7. **设置引导**: TutorialView 指导用户配置快捷指令自动化

### 2. 自动化设置

应用提供完整的分步教程，指导用户：

**第一步：创建自定义学习专注模式**
- 在系统设置中创建名为"Study"或"学习"的专注模式
- 配置允许的通知、联系人和界面效果

**第二步：设置快捷指令自动化**
用户需要在快捷指令 App 中创建两条个人自动化：

**自动化规则一：上课开启专注**
- 触发条件: 当"我的课程表"日历中的日程开始时
- 执行操作: 设定自定义的"Study"专注模式为"打开"

**自动化规则二：下课关闭专注**
- 触发条件: 当"我的课程表"日历中的日程结束时
- 执行操作: 设定"Study"专注模式为"关闭"

## 核心代码模块

### CalendarService.swift
负责所有 EventKit 相关操作：
- 请求日历访问权限
- 创建和管理专用课程表日历
- 将课程事件导入系统日历
- 处理重复规则 (RRULE) 解析

### ICSParser.swift
解析 .ics 文件：
- 提取课程基本信息（SUMMARY, DTSTART, DTEND, DESCRIPTION）
- 处理时区转换（UTC 到本地时间）
- 解析重复规则 (RRULE)，支持多种 UNTIL 日期格式
- 智能解析地点和教师信息（如 "GC300 Weikang Qian" → 地点："GC300"，教师："Weikang Qian"）
- 支持各种教室编码格式（DSY, DZY, GC, CRQ, XY, DXY, Lab 等）

### ContentView.swift
主界面实现：
- SwiftUI 响应式界面
- 集成 UIDocumentPicker 文件选择
- 权限状态管理和用户提示
- 导入进度显示和错误处理

### TutorialView.swift
分步骤教程界面：
- 完整的自定义专注模式创建指南
- 图文并茂的设置说明
- 支持设置 App 和快捷指令 App 的快速跳转
- 交互式步骤导航
- 明确指导用户配置"Study"专注模式

## 开发要求

- **iOS 版本**: 最低支持 iOS 16.0
- **Xcode 版本**: 15.0+
- **Swift 版本**: 5.0+
- **设备支持**: iPhone 和 iPad

## 权限说明

应用需要以下权限：

- **日历访问权限** (`NSCalendarsUsageDescription`): 用于创建课程表日历和导入课程事件
- **文件访问权限**: 通过 UIDocumentPicker 访问用户选择的 .ics 文件

## 安全和隐私

- 所有课程数据仅存储在用户设备的系统日历中
- 应用不会上传或存储任何个人信息
- 使用 Apple 官方 API，遵循最佳安全实践
- 支持沙盒安全机制

## 🚀 在您的 iPhone 上运行 AutoFocus

### ⚡ 快速开始

如果您已经有 Xcode 和开发环境，可以直接：

```bash
# 1. 打开项目
cd /Users/harry/Desktop/AutoFocus
open AutoFocus.xcodeproj

# 2. 在 Xcode 中：
#    - 更改 Bundle Identifier 为唯一值（如 com.yourname.autofocus）
#    - 选择您的 iPhone 作为运行目标
#    - 按 Cmd+R 运行

# 3. 在 iPhone 上信任开发者证书（如果需要）
# 4. 将 2025FA.ics 传输到 iPhone 的文件 App
# 5. 启动 AutoFocus 并导入课程表
```

### 详细指导

### 前提条件

1. **macOS 设备** 运行 macOS 13.0 或更高版本
2. **Xcode 15.0+** 从 Mac App Store 免费下载
3. **iPhone** 运行 iOS 16.0 或更高版本
4. **Apple ID** 用于代码签名（免费 Apple ID 即可）

### 步骤 1: 准备 Xcode 环境

1. **安装 Xcode**
   ```bash
   # 从 Mac App Store 搜索并安装 "Xcode"
   # 或使用命令行安装（需要先安装 Xcode Command Line Tools）
   xcode-select --install
   ```

2. **添加您的 Apple ID**
   - 打开 Xcode
   - 选择 `Xcode` > `Settings` (或 `Preferences`)
   - 点击 `Accounts` 标签
   - 点击左下角 `+` 号，选择 `Apple ID`
   - 输入您的 Apple ID 和密码登录

### 步骤 2: 配置项目

1. **打开项目**
   ```bash
   # 在终端中导航到项目目录
   cd /Users/harry/Desktop/AutoFocus

   # 打开 Xcode 项目
   open AutoFocus.xcodeproj
   ```

2. **配置 Bundle Identifier**
   - 在 Xcode 左侧项目导航器中点击最顶层的 "AutoFocus" 项目
   - 选择 "AutoFocus" target
   - 在 "Signing & Capabilities" 标签下
   - 将 "Bundle Identifier" 改为唯一标识，例如：
     ```
     com.yourname.autofocus
     ```
     （将 `yourname` 替换为您的名字或其他唯一标识）

3. **配置代码签名**
   - 在 "Signing & Capabilities" 部分
   - 确保勾选 "Automatically manage signing"
   - 在 "Team" 下拉菜单中选择您的 Apple ID
   - 如果看到错误，尝试更改 Bundle Identifier 为更独特的名称

### 步骤 3: 连接和准备您的 iPhone

1. **启用开发者模式**
   - 使用数据线将 iPhone 连接到 Mac
   - 在 iPhone 上信任该电脑
   - 前往 iPhone `设置` > `隐私与安全性` > `开发者模式`
   - 开启开发者模式（重启后生效）

2. **选择目标设备**
   - 在 Xcode 顶部工具栏中，点击设备选择器
   - 选择您连接的 iPhone（而不是模拟器）

### 步骤 4: 构建并安装应用

1. **构建项目**
   - 按 `Cmd + B` 或点击菜单 `Product` > `Build`
   - 等待构建完成，确保没有错误

2. **安装到 iPhone**
   - 按 `Cmd + R` 或点击播放按钮 ▶️
   - Xcode 会将应用安装到您的 iPhone 上

3. **信任开发者**
   - 首次运行时，iPhone 可能显示"未受信任的开发者"
   - 前往 iPhone `设置` > `通用` > `VPN 与设备管理`
   - 找到您的 Apple ID，点击并选择"信任"

### 步骤 5: 使用 AutoFocus

1. **启动应用**
   - 在 iPhone 上找到 AutoFocus 应用图标
   - 点击启动应用

2. **传输课程表文件**

   **方法一：使用 AirDrop（推荐）**
   - 在 Mac 上找到 `2025FA.ics` 文件
   - 右键点击文件，选择"共享" > "AirDrop"
   - 选择您的 iPhone，文件会自动保存到"文件"App

   **方法二：使用 iCloud Drive**
   - 将 `2025FA.ics` 上传到 iCloud Drive
   - 在 iPhone 上打开"文件"App > "iCloud Drive"
   - 下载该文件到本地

   **方法三：通过电子邮件**
   - 将 `2025FA.ics` 作为附件发送邮件给自己
   - 在 iPhone 上打开邮件
   - 点击附件并选择"存储到文件"

3. **导入课程表**
   - 在 AutoFocus 中点击"导入课程表 (.ics)"
   - 在文件选择器中找到并选择您的 `2025FA.ics` 文件
   - 等待解析完成（应该显示成功导入 56 个课程事件）

4. **按照教程设置**
   - 导入成功后点击"设置快捷指令自动化"
   - 按照 9 个步骤完成专注模式配置

## 🔧 故障排除

### 常见问题

**Q: 构建时出现"Bundle Identifier 已被使用"错误**
A: 在项目设置中更改 Bundle Identifier 为唯一值，如 `com.yourname.autofocus.unique`

**Q: 构建时出现 "Cannot find 'UIColor' in scope" 错误**
A: 这个问题已经修复，所有必要的 UIKit import 语句都已添加

**Q: iPhone 上显示"无法验证应用"**
A: 前往 iPhone `设置` > `通用` > `VPN 与设备管理` > 信任您的开发者证书

**Q: 应用闪退或无法导入文件**
A: 确保在 iPhone `设置` > `AutoFocus` 中允许了日历访问权限

**Q: 找不到 .ics 文件**
A: 确保文件保存在 iPhone 的"文件"App 中，可通过以下方式传输：
- AirDrop 从 Mac 传输到 iPhone
- 上传到 iCloud Drive 然后在 iPhone 上下载
- 通过电子邮件发送给自己然后保存

**Q: 快捷指令自动化不工作**
A: 检查：
- 是否正确选择了"我的课程表"日历
- 是否关闭了"运行前询问"开关
- 是否创建了自定义的"Study"专注模式

### 获取帮助

如果遇到问题，请检查：
1. Xcode 控制台是否有错误信息
2. iPhone 系统版本是否支持（iOS 16.0+）
3. Bundle Identifier 是否唯一
4. Apple ID 是否正确配置

## 📝 下一步

成功运行后，您可以：
1. 自定义专注模式的具体设置
2. 调整日历权限和通知设置
3. 根据需要修改课程表数据
4. 享受自动化的学习专注体验！

## 注意事项

- 确保 .ics 文件格式符合 iCalendar 标准
- 课程时间会自动转换为设备本地时区
- 快捷指令自动化需要用户手动配置，应用仅提供指引
- 建议关闭自动化的"运行前询问"选项以获得更好体验

## 扩展功能

可考虑的未来增强功能：
- 支持更多日历格式
- 自定义专注模式类型
- 课程提醒设置
- 学习时间统计
- 与其他学习应用的集成

---

*本项目完全基于 Apple 官方技术栈开发，确保稳定性和兼容性。*