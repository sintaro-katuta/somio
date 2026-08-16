import Foundation
import Observation

enum TomorrowOverride: Equatable {
    case none
    case alarm(Date)
    case skip
}

@MainActor
@Observable
final class AlarmStore {
    private enum Key {
        static let weekdayTime = "weekdayTime"
        static let weekendTime = "weekendTime"
        static let overrideKind = "tomorrowOverrideKind"
        static let overrideTime = "tomorrowOverrideTime"
        static let overrideDate = "tomorrowOverrideDate"
    }

    var weekdayTime: Date { didSet { persist() } }
    var weekendTime: Date { didSet { persist() } }
    var tomorrowOverride: TomorrowOverride { didSet { persist() } }
    let scheduler = AlarmScheduler()

    init(defaults: UserDefaults = .standard) {
        let calendar = Calendar.current
        let defaultWeekdayTime = calendar.date(bySettingHour: 7, minute: 0, second: 0, of: .now)!
        let storedWeekdayTime = defaults.object(forKey: Key.weekdayTime) as? Date ?? defaultWeekdayTime
        weekdayTime = storedWeekdayTime
        weekendTime = defaults.object(forKey: Key.weekendTime) as? Date
            ?? calendar.date(bySettingHour: 8, minute: 30, second: 0, of: .now)!

        let overrideDate = defaults.object(forKey: Key.overrideDate) as? Date
        switch defaults.string(forKey: Key.overrideKind) {
        case "alarm" where overrideDate != nil:
            tomorrowOverride = .alarm(defaults.object(forKey: Key.overrideTime) as? Date ?? storedWeekdayTime)
        case "skip" where overrideDate != nil:
            tomorrowOverride = .skip
        default:
            tomorrowOverride = .none
        }

        expireOverrideIfNeeded(now: .now)
    }

    func setTomorrowAlarm(at time: Date) {
        tomorrowOverride = .alarm(time)
        scheduleNextAlarm()
    }

    func skipTomorrow() {
        tomorrowOverride = .skip
        scheduleNextAlarm()
    }

    func clearTomorrowOverride() {
        tomorrowOverride = .none
        scheduleNextAlarm()
    }

    func authorizeAndSchedule() async -> Bool {
        guard await scheduler.requestAuthorization() else { return false }
        scheduleNextAlarm()
        return true
    }

    func scheduleNextAlarm() {
        let nextDate = alarmTimeForTomorrow()
        Task { await scheduler.replaceNextAlarm(at: nextDate) }
    }

    func routineTime(for date: Date, calendar: Calendar = .current) -> Date {
        let isWeekend = calendar.isDateInWeekend(date)
        let source = isWeekend ? weekendTime : weekdayTime
        let time = calendar.dateComponents([.hour, .minute], from: source)
        return calendar.date(bySettingHour: time.hour ?? 7, minute: time.minute ?? 0, second: 0, of: date)!
    }

    func tomorrowDate(from now: Date = .now, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now))!
    }

    func alarmTimeForTomorrow(from now: Date = .now, calendar: Calendar = .current) -> Date? {
        let tomorrow = tomorrowDate(from: now, calendar: calendar)
        switch tomorrowOverride {
        case .none:
            return routineTime(for: tomorrow, calendar: calendar)
        case .alarm(let time):
            let components = calendar.dateComponents([.hour, .minute], from: time)
            return calendar.date(bySettingHour: components.hour ?? 7, minute: components.minute ?? 0, second: 0, of: tomorrow)!
        case .skip:
            return nil
        }
    }

    func routineDescriptionAfterTomorrow(from now: Date = .now, calendar: Calendar = .current) -> String {
        let dayAfterTomorrow = calendar.date(byAdding: .day, value: 2, to: calendar.startOfDay(for: now))!
        let time = routineTime(for: dayAfterTomorrow, calendar: calendar)
        return "明後日からは \(calendar.isDateInWeekend(dayAfterTomorrow) ? "休日" : "平日") \(time.formatted(date: .omitted, time: .shortened)) に戻ります"
    }

    /// プロトタイプでは日付が変わった時点で一時変更を掃除する。
    /// 実アプリでは、Issue #7でアラーム完了イベントに紐付けて失効させる。
    func expireOverrideIfNeeded(now: Date) {
        let defaults = UserDefaults.standard
        guard let date = defaults.object(forKey: Key.overrideDate) as? Date else { return }
        if Calendar.current.startOfDay(for: date) < Calendar.current.startOfDay(for: now) {
            tomorrowOverride = .none
            scheduleNextAlarm()
        }
    }

    private func persist() {
        let defaults = UserDefaults.standard
        defaults.set(weekdayTime, forKey: Key.weekdayTime)
        defaults.set(weekendTime, forKey: Key.weekendTime)

        switch tomorrowOverride {
        case .none:
            defaults.removeObject(forKey: Key.overrideKind)
            defaults.removeObject(forKey: Key.overrideTime)
            defaults.removeObject(forKey: Key.overrideDate)
        case .alarm(let time):
            defaults.set("alarm", forKey: Key.overrideKind)
            defaults.set(time, forKey: Key.overrideTime)
            defaults.set(tomorrowDate(), forKey: Key.overrideDate)
        case .skip:
            defaults.set("skip", forKey: Key.overrideKind)
            defaults.set(tomorrowDate(), forKey: Key.overrideDate)
        }
    }
}
