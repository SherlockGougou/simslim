import Combine
import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
  case english = "en"
  case simplifiedChinese = "zh-Hans"

  var id: String { rawValue }

  var displayName: String {
    switch self {
    case .english: return "English"
    case .simplifiedChinese: return "简体中文"
    }
  }

  var locale: Locale { Locale(identifier: rawValue) }
}

final class LanguageStore: ObservableObject {
  static let shared = LanguageStore()
  private static let defaultsKey = "SimSlimLanguage"

  @Published var current: AppLanguage {
    didSet {
      UserDefaults.standard.set(current.rawValue, forKey: Self.defaultsKey)
      bundle = Self.bundle(for: current)
    }
  }

  private var bundle: Bundle

  init() {
    let saved = UserDefaults.standard.string(forKey: Self.defaultsKey)
    let initial: AppLanguage
    if let saved, let language = AppLanguage(rawValue: saved) {
      initial = language
    } else if Locale.preferredLanguages.first?.hasPrefix("zh") == true {
      initial = .simplifiedChinese
    } else {
      initial = .english
    }
    current = initial
    bundle = Self.bundle(for: initial)
  }

  var locale: Locale { current.locale }

  func text(_ key: String) -> String {
    guard current != .english else { return key }
    return bundle.localizedString(forKey: key, value: key, table: nil)
  }

  func format(_ key: String, _ arguments: CVarArg...) -> String {
    String(format: text(key), locale: locale, arguments: arguments)
  }

  func slimCategoryName(_ category: SlimCategory) -> String {
    guard current == .simplifiedChinese else { return category.name }
    return Self.slimChinese[category.id]?.name ?? category.name
  }

  func slimCategoryDescription(_ category: SlimCategory) -> String {
    guard current == .simplifiedChinese else { return category.description }
    return Self.slimChinese[category.id]?.description ?? category.description
  }

  func slimCategoryDownside(_ category: SlimCategory) -> String {
    guard current == .simplifiedChinese else { return category.downside }
    return Self.slimChinese[category.id]?.downside ?? category.downside
  }

  func diskCategoryName(_ category: DiskCleanupCategory) -> String {
    guard current == .simplifiedChinese else { return category.name }
    return Self.diskChinese[category.id]?.name ?? category.name
  }

  func diskCategoryDescription(_ category: DiskCleanupCategory) -> String {
    guard current == .simplifiedChinese else { return category.description }
    return Self.diskChinese[category.id]?.description ?? category.description
  }

  func diskCategoryDownside(_ category: DiskCleanupCategory) -> String {
    guard current == .simplifiedChinese else { return category.downside }
    return Self.diskChinese[category.id]?.downside ?? category.downside
  }

  func diskCategoryRecovery(_ category: DiskCleanupCategory) -> String {
    guard current == .simplifiedChinese else { return category.recovery }
    return Self.diskChinese[category.id]?.recovery ?? category.recovery
  }

  func diskCategoryRisk(_ category: DiskCleanupCategory) -> String {
    guard current == .simplifiedChinese else { return category.risk }
    return Self.diskChinese[category.id]?.risk ?? riskText(category.risk)
  }

  func riskText(_ risk: String) -> String {
    guard current == .simplifiedChinese else { return risk }
    switch risk {
    case "Lower risk": return "较低风险"
    case "Restored on demand": return "按需恢复"
    case "System managed": return "系统管理"
    default: return risk
    }
  }

  func storageName(_ storage: SimulatorDiskStorageMeasurement) -> String {
    guard current == .simplifiedChinese else { return storage.name }
    return Self.storageChinese[storage.id]?.name ?? storage.name
  }

  func storageDescription(_ storage: SimulatorDiskStorageMeasurement) -> String {
    guard current == .simplifiedChinese else { return storage.description }
    return Self.storageChinese[storage.id]?.description ?? storage.description
  }

  func serviceDescription(for category: SlimCategory, label: String) -> String {
    let fallback = category.serviceDescription(for: label)
    guard current == .simplifiedChinese, fallback == "Apple background service." else {
      return fallback
    }
    return "Apple 后台服务。"
  }

  func alwaysEnabledReason(_ service: AlwaysEnabledService) -> String {
    guard current == .simplifiedChinese else { return service.reason }
    return Self.alwaysEnabledChinese[service.label] ?? service.reason
  }

  func approximateMemoryText(_ megabytes: Int) -> String {
    current == .simplifiedChinese
      ? "占用约 \(megabytes) MB 内存"
      : "Uses ~\(megabytes) MB RAM"
  }

  func slimmingModeTitle(_ mode: SlimmingMode) -> String {
    switch (current, mode) {
    case (.simplifiedChinese, .memory): return "内存占用"
    case (.simplifiedChinese, .disk): return "磁盘占用"
    case (.english, .memory): return "Memory Use"
    case (.english, .disk): return "Disk Size"
    }
  }

  func stateTitle(_ state: ServiceSlimState) -> String {
    switch state {
    case .stock:
      return text("Stock")
    case .partial(let disabled, let total):
      return current == .simplifiedChinese
        ? "部分精简（\(disabled)/\(total)）"
        : "Partial (\(disabled)/\(total))"
    case .full(let total):
      return current == .simplifiedChinese
        ? "完全精简（\(total)/\(total)）"
        : "Fully slim (\(total)/\(total))"
    case .unknown:
      return text("Unknown while shutdown")
    }
  }

  func selectedCountText(_ count: Int) -> String {
    current == .simplifiedChinese ? "已选择 \(count) 台" : "\(count) selected"
  }

  func profileWillDisableText(_ count: Int) -> String {
    current == .simplifiedChinese
      ? "· 配置最多会关闭 \(count) 个服务"
      : "· profile will disable up to \(count) services"
  }

  func selectedForCleanupText(_ size: String) -> String {
    current == .simplifiedChinese
      ? "· 已选择清理 \(size)"
      : "· \(size) selected for cleanup"
  }

  func progressText(completed: Int, total: Int) -> String {
    current == .simplifiedChinese
      ? "\(completed) / \(total)"
      : "\(completed) of \(total)"
  }

  func updatedText(_ time: String) -> String {
    current == .simplifiedChinese ? "更新于 \(time)" : "Updated \(time)"
  }

  func noServicesMatchText(_ query: String) -> String {
    current == .simplifiedChinese
      ? "没有匹配“\(query)”的服务"
      : "No services match “\(query)”"
  }

  func upToServicesText(_ count: Int) -> String {
    current == .simplifiedChinese
      ? "最多会关闭 \(count) 个服务"
      : "Up to \(count) services will be disabled"
  }

  func batchRunningText(_ progress: BatchProgress) -> String {
    let action = text(progress.action)
    let names = progress.running.joined(separator: ", ")
    return names.isEmpty ? "\(action)…" : "\(action) \(names)…"
  }

  func destructiveVerb(_ action: SimulatorDestructiveAction) -> String {
    switch action {
    case .erase: return text("Erase")
    case .delete: return text("Delete")
    }
  }

  func destructiveWarning(_ action: SimulatorDestructiveAction) -> String {
    switch action {
    case .erase:
      return text(
        "All apps, data, settings, and service-slimming overrides will be removed. The simulator devices remain available, reset to stock, and shutdown. This cannot be undone."
      )
    case .delete:
      return text(
        "The selected simulator devices and all of their apps, data, and settings will be permanently removed. This cannot be undone."
      )
    }
  }

  func destructiveTitle(_ action: SimulatorDestructiveAction, count: Int) -> String {
    if current == .simplifiedChinese {
      return "\(destructiveVerb(action)) \(count) 台模拟器？"
    }
    let noun = count == 1 ? "Simulator" : "Simulators"
    return "\(destructiveVerb(action)) \(count) \(noun)?"
  }

  func destructiveButtonTitle(_ action: SimulatorDestructiveAction, count: Int) -> String {
    if current == .simplifiedChinese {
      return "\(destructiveVerb(action)) \(count) 台模拟器"
    }
    let noun = count == 1 ? "Simulator" : "Simulators"
    return "\(destructiveVerb(action)) \(noun)"
  }

  func permanentlyCleanTitle(count: Int) -> String {
    current == .simplifiedChinese
      ? "永久清理 \(count) 台模拟器？"
      : "Permanently Clean \(count) Simulator\(count == 1 ? "" : "s")?"
  }

  func copyName(_ name: String) -> String {
    current == .simplifiedChinese ? "\(name) 副本" : "\(name) Copy"
  }

  func copyUDIDLabel(_ name: String) -> String {
    current == .simplifiedChinese ? "复制 \(name) 的 UDID" : "Copy UDID for \(name)"
  }

  func approximatelyRemovedText(_ size: String) -> String {
    current == .simplifiedChinese
      ? "大约 \(size) 会立即删除，不会移到废纸篓。生成的数据会保持删除状态；按需语言数据可被 iOS 重新下载。"
      : "Approximately \(size) will be removed immediately, not moved to Trash. Generated data stays deleted; on-demand language data can be downloaded again by iOS."
  }

  func activityMessage(_ message: String) -> String {
    guard current == .simplifiedChinese else { return message }
    if message == "Done" { return "完成" }
    if let range = message.range(of: " finished for all ") {
      let action = text(String(message[..<range.lowerBound]))
      let remainder = String(message[range.upperBound...])
        .replacingOccurrences(of: " selected simulators", with: " 台所选模拟器")
      return "\(action) 已完成，共 \(remainder)"
    }
    if let range = message.range(of: " finished with ") {
      let action = text(String(message[..<range.lowerBound]))
      let remainder = String(message[range.upperBound...])
        .replacingOccurrences(of: " failure", with: " 个失败")
        .replacingOccurrences(of: " out of ", with: "，共 ")
        .replacingOccurrences(of: ". Check Activity for details.", with: "。请查看活动面板。")
      return "\(action) 已完成，\(remainder)"
    }
    let prefixes: [(String, String)] = [
      ("Refresh failed: ", "刷新失败："),
      ("Exported the service profile to ", "已导出服务配置到 "),
      ("Profile export failed: ", "导出服务配置失败："),
      ("Cleaning disk data from ", "正在清理磁盘数据："),
      ("Cleaned ", "已清理 "),
      ("Could not clean ", "无法清理 "),
      ("Erased ", "已抹掉 "),
      ("Deleted ", "已删除 "),
      ("Measured ", "已测量 "),
      ("Could not measure ", "无法测量 "),
      ("Cloning ", "正在克隆 "),
      ("Cloned ", "已克隆 "),
      ("Could not clone ", "无法克隆 "),
      ("Renaming ", "正在重命名 "),
      ("Renamed ", "已重命名 "),
      ("Could not rename ", "无法重命名 "),
      ("Booting ", "正在启动 "),
      ("Booted ", "已启动 "),
      ("Could not boot ", "无法启动 "),
      ("Shutting down ", "正在关闭 "),
      ("Shut down ", "已关闭 "),
      ("Could not shut down ", "无法关闭 "),
      ("Applying service profile to ", "正在应用服务配置到 "),
      ("Updated ", "已更新 "),
      ("Could not slim ", "无法精简 "),
      ("Restoring ", "正在恢复 "),
      ("Restored ", "已恢复 "),
      ("Could not restore ", "无法恢复 "),
      ("Could not erase ", "无法抹掉 "),
      ("Could not delete ", "无法删除 "),
      ("Disk analysis finished for all ", "磁盘分析已完成，共 "),
    ]
    for (english, chinese) in prefixes where message.hasPrefix(english) {
      var translated = chinese + String(message.dropFirst(english.count))
      translated =
        translated
        .replacingOccurrences(of: ": reclaimed ", with: "：已回收 ")
        .replacingOccurrences(of: ", including its service profile", with: "，包括服务配置")
      if translated.hasPrefix("已重命名 ") || translated.hasPrefix("正在重命名 ") {
        translated = translated.replacingOccurrences(of: " to ", with: " 为 ")
      }
      if translated.hasPrefix("已克隆 ") || translated.hasPrefix("正在克隆 ") {
        translated =
          translated
          .replacingOccurrences(of: " as ", with: " 为 ")
          .replacingOccurrences(of: ", including its service profile", with: "，包括服务配置")
      }
      if translated.hasPrefix("已测量 ") {
        translated = translated.replacingOccurrences(of: " processes, ", with: " 个进程，")
      }
      return translated
    }
    return
      message
      .replacingOccurrences(of: ": reclaimed ", with: "：已回收 ")
      .replacingOccurrences(of: " finished for all ", with: " 已完成，共 ")
  }

  private static func bundle(for language: AppLanguage) -> Bundle {
    guard
      let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
      let bundle = Bundle(path: path)
    else {
      return .main
    }
    return bundle
  }

  private struct CategoryCopy {
    let name: String
    let description: String
    let downside: String
  }

  private struct DiskCategoryCopy {
    let name: String
    let description: String
    let downside: String
    let recovery: String
    let risk: String
  }

  private struct StorageCopy {
    let name: String
    let description: String
  }

  private static let slimChinese: [String: CategoryCopy] = [
    "widgets": CategoryCopy(
      name: "小组件与墙纸",
      description: "主屏幕和锁屏海报、小组件与实时活动。",
      downside: "主屏幕和锁屏小组件、墙纸海报与实时活动会停止更新。"),
    "siri": CategoryCopy(
      name: "Siri 与智能服务",
      description: "Siri、Apple Intelligence、语音与设备端机器学习模型服务。",
      downside: "Siri、语音功能和 Apple Intelligence 服务不可用。"),
    "search": CategoryCopy(
      name: "Spotlight 与搜索",
      description: "设备端 Spotlight 与设置内搜索服务。",
      downside: "Spotlight 和设置搜索没有结果，文件 App 的最近项目和文稿选择器也无法载入。"),
    "icloud": CategoryCopy(
      name: "iCloud 与 Apple 账户",
      description: "iCloud 同步、Apple 账户、钥匙串与备份服务。",
      downside: "iCloud 同步、Apple 账户、钥匙串和备份流程将无法工作。"),
    "store": CategoryCopy(
      name: "App Store、推送与媒体",
      description: "App Store、推送通知、StoreKit 与媒体服务。",
      downside: "远程推送通知以及 StoreKit 或 App Store 测试将无法工作。"),
    "pim": CategoryCopy(
      name: "邮件、日历与联系人",
      description: "邮件、日历、联系人、提醒事项及相关同步服务。",
      downside: "联系人、日历、提醒事项以及依赖邮件的选择器或同步可能失败。"),
    "web": CategoryCopy(
      name: "Safari 同步与网页服务",
      description: "Safari 同步、网页推送、隐私与通用链接服务。",
      downside: "通用链接、Safari 同步或后台网页服务将无法工作。"),
    "family": CategoryCopy(
      name: "家人共享与屏幕使用时间",
      description: "家人共享、屏幕使用时间与使用情况跟踪。",
      downside: "家人共享、屏幕使用时间与使用情况跟踪会停止工作。"),
    "health": CategoryCopy(
      name: "健康、家庭与健身",
      description: "HealthKit、HomeKit 与健身服务。",
      downside: "HealthKit、HomeKit 与健身集成将无法工作。"),
    "photos": CategoryCopy(
      name: "照片与媒体分析",
      description: "照片图库、照片分析与媒体分析服务。",
      downside: "照片选择器、照片图库流程与媒体分析可能失败。"),
    "apps": CategoryCopy(
      name: "新闻、天气、地图与游戏",
      description: "新闻、天气、地图、提示与游戏服务。",
      downside: "新闻、天气、地图后台数据和游戏控制器服务不可用。"),
    "messaging": CategoryCopy(
      name: "信息与 FaceTime",
      description: "iMessage、FaceTime、通话与身份服务。",
      downside: "iMessage、FaceTime 及相关身份服务将无法工作。"),
    "connectivity": CategoryCopy(
      name: "共享与设备连接",
      description: "AirDrop、连续互通、CarPlay、Watch 与查找服务。",
      downside: "AirDrop、连续互通、CarPlay、Watch 与查找连接将无法工作。"),
    "telemetry": CategoryCopy(
      name: "广告、诊断与遥测",
      description: "DeviceCheck、广告隐私、分析、诊断与反馈服务。",
      downside: "DeviceCheck 以及分析、诊断与反馈服务不可用。"),
    "mdm": CategoryCopy(
      name: "设备管理",
      description: "声明式设备管理与受管理资源服务。",
      downside: "声明式设备管理以及依赖它的 MDM 或配置描述文件流程将无法工作。"),
    "other": CategoryCopy(
      name: "其他后台服务",
      description: "钱包、App Clips、业务服务、资源与杂项后台守护进程。",
      downside: "钱包、App Clips、辅助功能资源下载、商户、业务与杂项后台服务不可用。"),
  ]

  private static let diskChinese: [String: DiskCategoryCopy] = [
    "caches": DiskCategoryCopy(
      name: "系统与 App 缓存",
      description: "iOS 和已安装 App 生成的缓存文件。",
      downside: "下次启动可能变慢；下载或离线缓存内容可能消失。",
      recovery: "旧缓存内容会保持删除；App 会按需重新生成缓存。",
      risk: "较低风险"),
    "logs": DiskCategoryCopy(
      name: "日志与诊断",
      description: "统一日志、signpost、符号文本、崩溃日志和 App 日志目录。",
      downside: "现有诊断与崩溃历史会被删除。",
      recovery: "旧历史会保持删除；后续运行会生成新日志。",
      risk: "较低风险"),
    "temporary": DiskCategoryCopy(
      name: "临时文件",
      description: "模拟器和 App 临时目录中的文件。",
      downside: "错误使用临时存储的 App 可能丢失进行中的工作。",
      recovery: "旧内容会保持删除；App 会按需创建新的临时文件。",
      risk: "较低风险"),
    "linguistic-data": DiskCategoryCopy(
      name: "已下载的语言数据",
      description: "Siri、搜索和文本分析按需使用的语言模型。",
      downside: "在 iOS 重新下载语言包之前，语言相关功能可能受限。",
      recovery: "功能需要时，iOS 会重新下载语言包。",
      risk: "按需恢复"),
    "required-siri-assets": DiskCategoryCopy(
      name: "必需的 Siri 资源",
      description: "由 iOS 恢复的 Siri 理解、语音、声音和辅助功能下载资源。",
      downside: "不支持手动删除；iOS 会很快重新下载必需资源。",
      recovery: "必需资源会在启动后自动恢复。",
      risk: "系统管理"),
  ]

  private static let storageChinese: [String: StorageCopy] = [
    "installed-apps": StorageCopy(
      name: "已安装 App",
      description: "开发者安装的 App 和测试运行器包。内置 App 位于共享运行时中。"),
    "documents": StorageCopy(
      name: "文稿",
      description: "App 和 App 组 Documents 目录中的文件。"),
    "app-data": StorageCopy(
      name: "App 数据",
      description: "Documents 和清理类别之外的偏好设置、数据库与支持文件。"),
    "user-media": StorageCopy(
      name: "用户媒体",
      description: "模拟器媒体库中的照片、视频、下载内容和其他文件。"),
  ]

  private static let alwaysEnabledChinese: [String: String] = [
    "com.apple.assistantd": "承载听写服务；关闭后系统 Spotlight App 会泄漏内存。",
    "com.apple.gamed": "XCUITest 及时启动 App 所需（DTServiceHub / GameKit）。",
    "com.apple.sharingd": "系统分享面板所需。",
  ]
}
