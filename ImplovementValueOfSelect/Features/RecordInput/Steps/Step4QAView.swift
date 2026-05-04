import SwiftUI

struct Step4QAView: View {
    @Bindable var vm: RecordInputViewModel
    let onSave: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("最後に3つ質問します")
                        .font(.title3.bold())
                    Text("自由に答えてください")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                qaField(
                    number: 1,
                    question: "選ぶ前の期待と、実際の体験はどうでしたか？",
                    text: $vm.qaAnswer1
                )

                qaField(
                    number: 2,
                    question: "この体験で、自分の好みについて気づいたことはありますか？",
                    text: $vm.qaAnswer2
                )

                qaField(
                    number: 3,
                    question: "次回、同じ選び方をしますか？",
                    text: $vm.qaAnswer3
                )

                if let error = vm.errorMessage {
                    Text(error).foregroundStyle(.red).font(.caption)
                }

                Button {
                    onSave()
                } label: {
                    Group {
                        if vm.isLoading { ProgressView() }
                        else { Text("記録を保存") }
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(vm.isLoading)
                .padding(.top, 8)

                Button("スキップして保存") {
                    vm.qaAnswer1 = ""
                    vm.qaAnswer2 = ""
                    vm.qaAnswer3 = ""
                    onSave()
                }
                .frame(maxWidth: .infinity)
                .foregroundStyle(.secondary)
                .disabled(vm.isLoading)
            }
            .padding()
        }
    }

    @ViewBuilder
    private func qaField(number: Int, question: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Q\(number)  \(question)")
                .font(.subheadline)
            TextField("回答（任意）", text: text, axis: .vertical)
                .lineLimit(3, reservesSpace: true)
                .textFieldStyle(.roundedBorder)
        }
    }
}
