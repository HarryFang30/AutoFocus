import Foundation

struct CourseEvent {
    let summary: String
    let startDate: Date
    let endDate: Date
    let recurrenceRule: String?
    let location: String?
    let description: String?
    let teacher: String?
}

class ICSParser {
    static func parse(data: Data) -> [CourseEvent] {
        guard let content = String(data: data, encoding: .utf8) else {
            return []
        }

        return parseICSContent(content)
    }

    private static func parseICSContent(_ content: String) -> [CourseEvent] {
        var events: [CourseEvent] = []
        let lines = content.components(separatedBy: .newlines)

        var currentEvent: [String: String] = [:]
        var inEvent = false

        for line in lines {
            let trimmedLine = line.trimmingCharacters(in: .whitespacesAndNewlines)

            if trimmedLine == "BEGIN:VEVENT" {
                inEvent = true
                currentEvent = [:]
            } else if trimmedLine == "END:VEVENT" {
                inEvent = false
                if let event = createEvent(from: currentEvent) {
                    events.append(event)
                }
            } else if inEvent {
                parseEventLine(trimmedLine, into: &currentEvent)
            }
        }

        return events
    }

    private static func parseEventLine(_ line: String, into event: inout [String: String]) {
        let components = line.components(separatedBy: ":")
        guard components.count >= 2 else { return }

        let key = components[0]
        let value = components.dropFirst().joined(separator: ":")

        if key.hasPrefix("DTSTART") {
            event["DTSTART"] = value
        } else if key.hasPrefix("DTEND") {
            event["DTEND"] = value
        } else if key == "SUMMARY" {
            event["SUMMARY"] = value
        } else if key == "LOCATION" {
            event["LOCATION"] = value
        } else if key == "RRULE" {
            event["RRULE"] = value
        } else if key == "DESCRIPTION" {
            event["DESCRIPTION"] = value
        }
    }

    private static func createEvent(from eventData: [String: String]) -> CourseEvent? {
        guard let summary = eventData["SUMMARY"],
              let startDateString = eventData["DTSTART"],
              let endDateString = eventData["DTEND"],
              let startDate = parseDate(startDateString),
              let endDate = parseDate(endDateString) else {
            return nil
        }

        let (location, teacher) = parseLocationAndTeacher(eventData["LOCATION"])

        return CourseEvent(
            summary: summary,
            startDate: startDate,
            endDate: endDate,
            recurrenceRule: eventData["RRULE"],
            location: location,
            description: eventData["DESCRIPTION"],
            teacher: teacher
        )
    }

    private static func parseLocationAndTeacher(_ locationString: String?) -> (location: String?, teacher: String?) {
        guard let locationString = locationString, !locationString.isEmpty else {
            return (nil, nil)
        }

        let trimmed = locationString.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.components(separatedBy: " ")

        if parts.count >= 2 {
            let firstPart = parts[0]
            let remainingParts = Array(parts.dropFirst())

            if isValidRoomCode(firstPart) {
                let teacher = remainingParts.joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
                return (firstPart, teacher.isEmpty ? nil : teacher)
            } else {
                return (trimmed, nil)
            }
        } else {
            return (trimmed, nil)
        }
    }

    private static func isValidRoomCode(_ code: String) -> Bool {
        return code.contains("-") || code.contains(":") ||
               code.hasPrefix("DSY") || code.hasPrefix("DZY") ||
               code.hasPrefix("GC") || code.hasPrefix("CRQ") ||
               code.hasPrefix("XY") || code.hasPrefix("DXY") ||
               code.hasPrefix("Lab") || code.hasSuffix(":")
    }

    private static func parseDate(_ dateString: String) -> Date? {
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