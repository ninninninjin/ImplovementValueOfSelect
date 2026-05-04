import SwiftUI

struct Step2TagsNoteView: View {
    @Bindable var vm: RecordInputViewModel
    let onNext: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("選んだ理由は？")
                    .font(.title3.bold())
                Text("複数選択OK")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                // 10個のタグ
                FlowLayout(spacing: 10) {
                    ForEach(Tag.allCases, id: \.self) { tag in
                        TagChipView(
                            label: tag.rawValue,
                            isSelected: vm.selectedTags.contains(tag.rawValue)
                        ) {
                            if vm.selectedTags.contains(tag.rawValue) {
                                vm.selectedTags.remove(tag.rawValue)
                            } else {
                                vm.selectedTags.insert(tag.rawValue)
                            }
                        }
                    }
                }

                // その他タグ
                VStack(alignment: .leading, spacing: 6) {
                    Text("その他").font(.caption).foregroundStyle(.secondary)
                    TextField("自由入力", text: $vm.customTag)
                        .textFieldStyle(.roundedBorder)
                }

                Divider()

                // メモ
                VStack(alignment: .leading, spacing: 6) {
                    Text("メモ（任意）").font(.caption).foregroundStyle(.secondary)
                    TextField("気になったことなど...", text: $vm.note, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                        .textFieldStyle(.roundedBorder)
                }

                Button("次へ") { onNext() }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.top, 8)
            }
            .padding()
        }
    }
}
