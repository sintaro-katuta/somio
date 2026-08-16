import AlarmKit
import Foundation
import Observation
import SwiftUI

struct SomioAlarmMetadata: AlarmMetadata {}

@MainActor
@Observable
final class AlarmScheduler {
    enum Status: Equatable { case notDetermined, authorized, denied, scheduled, error(String) }

    private let manager = AlarmManager.shared
    private let identifierKey = "somioScheduledAlarmID"
    var status: Status = .notDetermined

    init() { refreshAuthorizationStatus() }

    func requestAuthorization() async -> Bool {
        do {
            let authorization = try await manager.requestAuthorization()
            refreshAuthorizationStatus(authorization)
            return authorization == .authorized
        } catch {
            status = .error("アラームの許可を確認できませんでした")
            return false
        }
    }

    func replaceNextAlarm(at date: Date?) async {
        guard manager.authorizationState == .authorized else { status = .denied; return }
        cancelScheduledAlarm()
        guard let date else { status = .authorized; return }
        do {
            let presentation = AlarmPresentation(alert: .init(title: "Somio"))
            let attributes = AlarmAttributes(presentation: presentation, metadata: SomioAlarmMetadata(), tintColor: .indigo)
            let configuration = AlarmManager.AlarmConfiguration.alarm(schedule: .fixed(date), attributes: attributes, sound: .default)
            let id = UUID()
            _ = try await manager.schedule(id: id, configuration: configuration)
            UserDefaults.standard.set(id.uuidString, forKey: identifierKey)
            status = .scheduled
        } catch {
            status = .error("アラームを設定できませんでした")
        }
    }

    func cancelScheduledAlarm() {
        guard let rawID = UserDefaults.standard.string(forKey: identifierKey), let id = UUID(uuidString: rawID) else { return }
        try? manager.cancel(id: id)
        UserDefaults.standard.removeObject(forKey: identifierKey)
    }

    private func refreshAuthorizationStatus(_ authorization: AlarmManager.AuthorizationState? = nil) {
        switch authorization ?? manager.authorizationState {
        case .authorized: status = .authorized
        case .denied: status = .denied
        case .notDetermined: status = .notDetermined
        @unknown default: status = .notDetermined
        }
    }
}
