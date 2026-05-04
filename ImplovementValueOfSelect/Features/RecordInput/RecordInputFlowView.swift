import SwiftUI

struct RecordInputFlowView: View {
    @Environment(AuthViewModel.self) private var authVM
    @Environment(\.dismiss) private var dismiss
    @State private var vm = RecordInputViewModel()
    @State private var currentStep = 1
    @State private var savedRecord: Record?

    private let totalSteps = 4

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // プログレスバー
                ProgressView(value: Double(currentStep), total: Double(totalSteps))
                    .padding(.horizontal)
                    .padding(.top, 8)

                // ステップ表示
                switch currentStep {
                case 1: Step1CategoryStoreView(vm: vm, onNext: { currentStep = 2 })
                case 2: Step2TagsNoteView(vm: vm, onNext: { currentStep = 3 })
                case 3: Step3SatisfactionView(vm: vm, onNext: { currentStep = 4 })
                case 4: Step4QAView(vm: vm, onSave: saveRecord)
                default: EmptyView()
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if currentStep == 1 {
                        Button("キャンセル") { dismiss() }
                    } else {
                        Button {
                            currentStep -= 1
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("\(currentStep) / \(totalSteps)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationDestination(item: $savedRecord) { record in
                RecordCompletionView(record: record, onDone: { dismiss() })
            }
        }
    }

    private func saveRecord() {
        guard let userId = authVM.currentUserId else { return }
        Task {
            if let record = await vm.save(userId: userId) {
                savedRecord = record
            }
        }
    }
}
