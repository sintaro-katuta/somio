import SwiftUI

struct ChangeTomorrowView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var store: AlarmStore
    @State private var selectedTime = Date.now

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                Text("明日だけ変更")
                    .font(.title2.bold())
                Text("普段のルールは変わりません。明日のアラーム後、自動で元に戻ります。")
                    .foregroundStyle(.secondary)

                DatePicker("起きる時刻", selection: $selectedTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)

                Button("明日だけこの時刻にする") {
                    store.setTomorrowAlarm(at: selectedTime)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .frame(maxWidth: .infinity)

                Button("明日は鳴らさない", role: .destructive) {
                    store.skipTomorrow()
                    dismiss()
                }
                .frame(maxWidth: .infinity)

                Spacer()
            }
            .padding(24)
            .navigationTitle("Somio")
            .navigationBarTitleDisplayMode(.inline)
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
    }
}
