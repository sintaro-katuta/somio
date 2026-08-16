import SwiftUI

struct ChangeTomorrowView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var store: AlarmStore
    @State private var selectedTime = Date.now

    var body: some View {
        NavigationStack {
            ZStack {
                SomioTheme.mist.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                    Text("明日だけ変更")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(SomioTheme.ink)
                    Text("普段のルールは変わりません。明日のアラーム後、自動で元に戻ります。")
                        .font(.subheadline)
                        .foregroundStyle(SomioTheme.quiet)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("起きる時刻").font(.headline)
                        DatePicker("起きる時刻", selection: $selectedTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                            .datePickerStyle(.wheel)
                            .frame(height: 180)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(SomioTheme.mist, in: RoundedRectangle(cornerRadius: 24, style: .continuous))

                    VStack(alignment: .leading, spacing: 8) {
                        Label("一度だけの変更", systemImage: "arrow.uturn.backward.circle")
                            .font(.subheadline.weight(.semibold))
                        Text(store.routineDescriptionAfterTomorrow())
                            .font(.footnote)
                            .foregroundStyle(SomioTheme.quiet)
                    }
                    .padding(16)
                    .background(SomioTheme.lavenderSoft.opacity(0.5), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 12)
                    .padding(.bottom, 160)
                }
            }
            .safeAreaInset(edge: .bottom) { actionArea }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { dismiss() }
                }
            }
            .onAppear {
                if case .alarm(let time) = store.tomorrowOverride { selectedTime = time }
                else { selectedTime = store.alarmTimeForTomorrow() ?? store.weekdayTime }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var actionArea: some View {
        VStack(spacing: 10) {
            Button("明日だけこの時刻にする") {
                store.setTomorrowAlarm(at: selectedTime)
                dismiss()
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .foregroundStyle(.white)
            .background(SomioTheme.lavender, in: Capsule())

            Button("明日は鳴らさない", role: .destructive) {
                store.skipTomorrow()
                dismiss()
            }
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 24)
        .padding(.top, 14)
        .padding(.bottom, 8)
        .background(SomioTheme.mist.opacity(0.96))
    }
}
