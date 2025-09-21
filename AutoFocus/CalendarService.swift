import EventKit
import Foundation
import UIKit

class CalendarService: ObservableObject {
    private let eventStore = EKEventStore()
    @Published var authorizationStatus: EKAuthorizationStatus = .notDetermined
    @Published var isProcessing = false
    @Published var lastError: String?

    init() {
        authorizationStatus = EKEventStore.authorizationStatus(for: .event)
    }

    func requestCalendarAccess() async -> Bool {
        do {
            let granted = try await eventStore.requestAccess(to: .event)
            await MainActor.run {
                self.authorizationStatus = EKEventStore.authorizationStatus(for: .event)
            }
            return granted
        } catch {
            await MainActor.run {
                self.lastError = "无法获取日历权限: \(error.localizedDescription)"
            }
            return false
        }
    }

    func createCourseScheduleCalendar() -> EKCalendar? {
        if #available(iOS 17.0, *) {
            guard authorizationStatus == .authorized || authorizationStatus == .fullAccess || authorizationStatus == .writeOnly else { return nil }
        } else {
            guard authorizationStatus == .authorized else { return nil }
        }

        // 首先尝试找到已存在的课程表日历
        let existingCalendar = findCourseScheduleCalendar()
        if let calendar = existingCalendar {
            return calendar
        }

        // 尝试创建新的课程表日历
        let newCalendar = EKCalendar(for: .event, eventStore: eventStore)
        newCalendar.title = "我的课程表"
        newCalendar.cgColor = UIColor.systemBlue.cgColor

        // 尝试找到可用的数据源
        var availableSource: EKSource?

        if let localSource = eventStore.defaultCalendarForNewEvents?.source {
            availableSource = localSource
        } else if let iCloudSource = eventStore.sources.first(where: { $0.sourceType == .calDAV }) {
            availableSource = iCloudSource
        } else if let localSource = eventStore.sources.first(where: { $0.sourceType == .local }) {
            availableSource = localSource
        }

        if let source = availableSource {
            newCalendar.source = source

            do {
                try eventStore.saveCalendar(newCalendar, commit: true)
                return newCalendar
            } catch {
                print("无法创建新日历，将使用默认日历: \(error.localizedDescription)")
                // 如果创建失败，使用默认日历作为备选方案
                return useDefaultCalendarAsFallback()
            }
        } else {
            // 如果没有可用的数据源，使用默认日历
            return useDefaultCalendarAsFallback()
        }
    }

    private func useDefaultCalendarAsFallback() -> EKCalendar? {
        // 使用默认日历作为备选方案
        if let defaultCalendar = eventStore.defaultCalendarForNewEvents {
            lastError = "无法创建专用课程表日历，将使用默认日历「\(defaultCalendar.title)」导入课程"
            return defaultCalendar
        }

        // 如果连默认日历都没有，尝试找到任何可写的日历
        let writableCalendars = eventStore.calendars(for: .event).filter { calendar in
            calendar.allowsContentModifications
        }

        if let firstWritableCalendar = writableCalendars.first {
            lastError = "无法创建专用课程表日历，将使用现有日历「\(firstWritableCalendar.title)」导入课程"
            return firstWritableCalendar
        }

        lastError = "未找到可用的日历。请检查您的日历设置或联系管理员。"
        return nil
    }

    private func findCourseScheduleCalendar() -> EKCalendar? {
        return eventStore.calendars(for: .event).first { $0.title == "我的课程表" }
    }

    func importCourseEvents(_ courseEvents: [CourseEvent]) async -> (success: Bool, calendarName: String) {
        guard let calendar = createCourseScheduleCalendar() else {
            await MainActor.run {
                self.lastError = "无法创建或找到课程表日历"
            }
            return (false, "")
        }

        await MainActor.run {
            self.isProcessing = true
        }

        var successCount = 0

        for courseEvent in courseEvents {
            if await createCalendarEvent(from: courseEvent, in: calendar) {
                successCount += 1
            }
        }

        let finalSuccessCount = successCount
        let totalCount = courseEvents.count

        await MainActor.run {
            self.isProcessing = false
            if finalSuccessCount == totalCount {
                self.lastError = nil
            } else {
                self.lastError = "部分课程导入失败。成功导入 \(finalSuccessCount)/\(totalCount) 个课程。"
            }
        }

        return (successCount > 0, calendar.title)
    }

    private func createCalendarEvent(from courseEvent: CourseEvent, in calendar: EKCalendar) async -> Bool {
        let event = EKEvent(eventStore: eventStore)
        event.title = courseEvent.summary
        event.startDate = courseEvent.startDate
        event.endDate = courseEvent.endDate
        event.calendar = calendar

        if let location = courseEvent.location {
            if let teacher = courseEvent.teacher {
                event.location = "\(location) (\(teacher))"
            } else {
                event.location = location
            }
        }

        if let rrule = courseEvent.recurrenceRule {
            event.recurrenceRules = parseRecurrenceRule(rrule)
        }

        do {
            try eventStore.save(event, span: .futureEvents)
            return true
        } catch {
            await MainActor.run {
                print("创建事件失败: \(error.localizedDescription)")
            }
            return false
        }
    }

    private func parseRecurrenceRule(_ rruleString: String) -> [EKRecurrenceRule]? {
        let components = rruleString.components(separatedBy: ";")
        var frequency: EKRecurrenceFrequency?
        var interval = 1
        var endDate: Date?

        for component in components {
            let parts = component.components(separatedBy: "=")
            guard parts.count == 2 else { continue }

            let key = parts[0]
            let value = parts[1]

            switch key {
            case "FREQ":
                switch value {
                case "DAILY":
                    frequency = .daily
                case "WEEKLY":
                    frequency = .weekly
                case "MONTHLY":
                    frequency = .monthly
                case "YEARLY":
                    frequency = .yearly
                default:
                    break
                }
            case "INTERVAL":
                interval = Int(value) ?? 1
            case "UNTIL":
                endDate = parseUntilDate(value)
            default:
                break
            }
        }

        guard let freq = frequency else { return nil }

        let recurrenceEnd = endDate != nil ? EKRecurrenceEnd(end: endDate!) : nil
        let rule = EKRecurrenceRule(recurrenceWith: freq,
                                   interval: interval,
                                   end: recurrenceEnd)
        return [rule]
    }

    private func parseUntilDate(_ dateString: String) -> Date? {
        let formatter = DateFormatter()

        if dateString.contains("T") && dateString.hasSuffix("Z") {
            formatter.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
            formatter.timeZone = TimeZone(abbreviation: "UTC")
        } else if dateString.contains("T") {
            formatter.dateFormat = "yyyyMMdd'T'HHmmss"
            formatter.timeZone = TimeZone.current
        } else {
            formatter.dateFormat = "yyyyMMdd"
            formatter.timeZone = TimeZone.current
        }

        return formatter.date(from: dateString)
    }
}