import SwiftUI

struct RoutineSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var store: AlarmStore

    var body: some View {
        NavigationStack {
            Form {
                Section("いつもの起床時刻") {
                    DatePicker("平日", selection: $store.weekdayTime, displayedComponents: .hourAndMinute)
                    DatePicker("休日", selection: $store.weekendTime, displayedComponents: .hourAndMinute)
                }

                Section {
                    Text("ここで変更しても、明日だけの変更がある場合は一時変更が優先されます。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("通常設定")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") { dismiss() }
                }
            }
        }
    }
}
