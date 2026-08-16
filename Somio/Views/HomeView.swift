import SwiftUI
import UIKit

struct HomeView: View {
    @Environment(\.openURL) private var openURL
    @Bindable var store: AlarmStore
    @State private var isShowingTomorrowSheet = false
    @State private var isShowingSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                SomioTheme.mist.ignoresSafeArea()
                VStack(spacing: 0) {
                    header
                    Spacer(minLength: 32)
                    nextAlarmCard
                    Spacer(minLength: 28)
                    Button {
                        isShowingTomorrowSheet = true
                    } label: {
                        Label("明日だけ変更", systemImage: "sparkles")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                    .background(SomioTheme.lavender, in: Capsule())

                    if store.tomorrowOverride != .none {
                        Button("通常のルールに戻す") { store.clearTomorrowOverride() }
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(SomioTheme.quiet)
                            .padding(.top, 18)
                    }

                    Spacer()
                    alarmState
                    if needsAlarmAction {
                        Button(alarmActionTitle) {
                            performAlarmAction()
                        }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(SomioTheme.lavender)
                        .padding(.top, 10)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(isPresented: $isShowingTomorrowSheet) {
                ChangeTomorrowView(store: store)
            }
            .sheet(isPresented: $isShowingSettings) {
                RoutineSettingsView(store: store)
            }
            .onAppear { store.expireOverrideIfNeeded(now: .now) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private var nextAlarmCard: some View {
        VStack(spacing: 14) {
            Image(systemName: store.tomorrowOverride == .skip ? "moon.zzz.fill" : "sun.horizon.fill")
                .font(.title2)
                .foregroundStyle(SomioTheme.lavender)
                .padding(12)
                .background(.white.opacity(0.7), in: Circle())
            Text(store.tomorrowOverride == .skip ? "明日の朝" : "次のアラーム")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(SomioTheme.quiet)

            if let time = store.alarmTimeForTomorrow() {
                Text(time.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 76, weight: .medium, design: .rounded))
                    .monospacedDigit()
                Text("明日・\(statusText)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(SomioTheme.quiet)
            } else {
                Image(systemName: "moon.zzz.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.indigo)
                Text("明日は鳴らしません")
                    .font(.title2.weight(.semibold))
                Text("一日限定の休止")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(SomioTheme.quiet)
            }

            if store.tomorrowOverride != .none {
                Capsule().fill(SomioTheme.lavender.opacity(0.16)).frame(width: 32, height: 3).padding(.vertical, 2)
                Text(store.routineDescriptionAfterTomorrow())
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(SomioTheme.quiet)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 34)
        .padding(.horizontal, 24)
        .background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 36, style: .continuous))
        .shadow(color: SomioTheme.lavender.opacity(0.10), radius: 30, y: 16)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("SOMIO").font(.caption.weight(.bold)).tracking(3).foregroundStyle(SomioTheme.quiet)
                Text("おやすみなさい").font(.title3.weight(.semibold)).foregroundStyle(SomioTheme.ink)
            }
            Spacer()
            Button { isShowingSettings = true } label: {
                Image(systemName: "slider.horizontal.3").font(.headline).frame(width: 42, height: 42)
            }
            .foregroundStyle(SomioTheme.lavender)
            .background(.white.opacity(0.85), in: Circle())
        }
    }

    @ViewBuilder private var alarmState: some View {
        HStack(spacing: 10) {
            Image(systemName: schedulerSymbol)
            Text(schedulerText).font(.footnote.weight(.medium))
            Spacer()
        }
        .foregroundStyle(SomioTheme.quiet)
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(.white.opacity(0.88), in: Capsule())
    }

    private var schedulerText: String {
        switch store.scheduler.status {
        case .scheduled: return "アラームは設定されています"
        case .authorized: return "アラームを準備しています"
        case .notDetermined: return "アラームの許可が必要です"
        case .denied: return "アラームが許可されていません"
        case .error(let message): return message
        }
    }

    private var schedulerSymbol: String { store.scheduler.status == .scheduled ? "checkmark.circle.fill" : "exclamationmark.circle" }

    private var needsAlarmAction: Bool {
        switch store.scheduler.status {
        case .notDetermined, .denied: true
        default: false
        }
    }

    private var alarmActionTitle: String {
        store.scheduler.status == .denied ? "設定を開く" : "アラームを許可する"
    }

    private func performAlarmAction() {
        if store.scheduler.status == .denied {
            openURL(URL(string: UIApplication.openSettingsURLString)!)
        } else {
            Task { _ = await store.authorizeAndSchedule() }
        }
    }

    private var statusText: String {
        switch store.tomorrowOverride {
        case .none:
            let tomorrow = store.tomorrowDate()
            return Calendar.current.isDateInWeekend(tomorrow) ? "休日ルール" : "平日ルール"
        case .alarm:
            return "明日だけの変更"
        case .skip:
            return ""
        }
    }
}
