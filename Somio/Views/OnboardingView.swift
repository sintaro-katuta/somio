import SwiftUI

struct OnboardingView: View {
    @Bindable var store: AlarmStore
    let onComplete: () -> Void
    @State private var showPermissionMessage = false

    var body: some View {
        NavigationStack {
            ZStack {
                SomioTheme.mist.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 28) {
                Spacer()
                Text("いつもの朝を\n設定しましょう")
                    .font(.system(size: 38, weight: .bold, design: .rounded))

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
                        if await store.authorizeAndSchedule() { onComplete() }
                        else { showPermissionMessage = true }
                    }
                }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .frame(maxWidth: .infinity)

                Spacer()
            }
            .padding(24)
            }
            .alert("アラームの許可が必要です", isPresented: $showPermissionMessage) {
                Button("確認") {}
            } message: {
                Text("Somioは、設定した時刻に確実にお知らせするためにアラームの許可を使用します。")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
