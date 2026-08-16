import SwiftUI

struct HomeView: View {
    @Bindable var store: AlarmStore
    @State private var isShowingTomorrowSheet = false
    @State private var isShowingSettings = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("SOMIO")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .tracking(2)

                nextAlarmCard

                Button("明日だけ変更") {
                    isShowingTomorrowSheet = true
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                if store.tomorrowOverride != .none {
                    Button("通常のルールに戻す", role: .cancel) {
                        store.clearTomorrowOverride()
                    }
                    .font(.subheadline)
                }

                Spacer()

                Text("これは機能検証用プロトタイプです。実際のアラーム通知はまだ設定されません。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("通常設定", systemImage: "slider.horizontal.3") {
                        isShowingSettings = true
                    }
                }
            }
            .sheet(isPresented: $isShowingTomorrowSheet) {
                ChangeTomorrowView(store: store)
            }
            .sheet(isPresented: $isShowingSettings) {
                RoutineSettingsView(store: store)
            }
            .onAppear { store.expireOverrideIfNeeded(now: .now) }
        }
    }

    @ViewBuilder
    private var nextAlarmCard: some View {
        VStack(spacing: 12) {
            Text(store.tomorrowOverride == .skip ? "明日のアラーム" : "次のアラーム")
                .font(.headline)
                .foregroundStyle(.secondary)

            if let time = store.alarmTimeForTomorrow() {
                Text(time.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 68, weight: .medium, design: .rounded))
                    .monospacedDigit()
                Text(statusText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Image(systemName: "moon.zzz.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.indigo)
                Text("明日は鳴らしません")
                    .font(.title2.weight(.semibold))
                Text("一時変更中")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if store.tomorrowOverride != .none {
                Divider().padding(.vertical, 4)
                Text(store.routineDescriptionAfterTomorrow())
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 20)
        .background(.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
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
