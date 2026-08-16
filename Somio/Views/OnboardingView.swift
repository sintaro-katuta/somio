import SwiftUI

struct OnboardingView: View {
    @Bindable var store: AlarmStore
    let onComplete: () -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 28) {
                Spacer()
                Text("いつもの朝を\n+設定しましょう")
                    .font(.largeTitle.bold())

                Text("普段の起床時刻を一度決めれば、Somioが次のアラームを覚えておきます。変わる日だけ、明日限定で変更できます。")
                    .foregroundStyle(.secondary)

                VStack(spacing: 0) {
                    DatePicker("平日", selection: $store.weekdayTime, displayedComponents: .hourAndMinute)
                    Divider()
                    DatePicker("休日", selection: $store.weekendTime, displayedComponents: .hourAndMinute)
                }
                .datePickerStyle(.compact)
                .padding()
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                Button("このルールで始める") {
                    Task {
                        await store.authorizeAndSchedule()
                        onComplete()
                    }
                }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .frame(maxWidth: .infinity)

                Spacer()
            }
            .padding(24)
        }
    }
}
