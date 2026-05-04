import SwiftUI
import PhotosUI

struct Step3SatisfactionView: View {
    @Bindable var vm: RecordInputViewModel
    let onNext: () -> Void
    @State private var photoItem: PhotosPickerItem?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // 満足度
                VStack(alignment: .leading, spacing: 12) {
                    Text("満足度")
                        .font(.title3.bold())

                    HStack(spacing: 8) {
                        ForEach(1...5, id: \.self) { star in
                            Button {
                                vm.satisfaction = star
                            } label: {
                                Image(systemName: star <= vm.satisfaction ? "star.fill" : "star")
                                    .font(.system(size: 36))
                                    .foregroundStyle(star <= vm.satisfaction ? .yellow : .gray)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)

                    HStack {
                        Text("がっかり").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Text("最高！").font(.caption).foregroundStyle(.secondary)
                    }
                }

                Divider()

                // 感想
                VStack(alignment: .leading, spacing: 6) {
                    Text("感想（任意）").font(.caption).foregroundStyle(.secondary)
                    TextField("どうでしたか？", text: $vm.impression, axis: .vertical)
                        .lineLimit(4, reservesSpace: true)
                        .textFieldStyle(.roundedBorder)
                }

                // 写真
                VStack(alignment: .leading, spacing: 6) {
                    Text("写真（任意・1枚）").font(.caption).foregroundStyle(.secondary)

                    if let imageData = vm.selectedImageData,
                       let uiImage = UIImage(data: imageData) {
                        ZStack(alignment: .topTrailing) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            Button {
                                vm.selectedImageData = nil
                                photoItem = nil
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(.white)
                                    .padding(8)
                            }
                        }
                    } else {
                        PhotosPicker(selection: $photoItem, matching: .images) {
                            Label("写真を追加", systemImage: "photo.badge.plus")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(.systemGray6))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
                .onChange(of: photoItem) { _, item in
                    Task {
                        if let data = try? await item?.loadTransferable(type: Data.self) {
                            vm.selectedImageData = compressImage(data: data, maxBytes: 1_000_000)
                        }
                    }
                }

                Button("次へ") { onNext() }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!vm.canProceedStep3)
                    .padding(.top, 8)

                Button("感想・写真をスキップ") { onNext() }
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
    }

    private func compressImage(data: Data, maxBytes: Int) -> Data {
        guard data.count > maxBytes,
              let image = UIImage(data: data) else { return data }
        let quality = min(1.0, Double(maxBytes) / Double(data.count))
        return image.jpegData(compressionQuality: quality) ?? data
    }
}
