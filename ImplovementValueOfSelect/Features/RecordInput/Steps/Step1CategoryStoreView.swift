import SwiftUI

struct Step1CategoryStoreView: View {
    @Bindable var vm: RecordInputViewModel
    let onNext: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // カテゴリ
                VStack(alignment: .leading, spacing: 12) {
                    Text("どんなお店でしたか？")
                        .font(.title3.bold())

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(SubCategory.allCases, id: \.self) { category in
                            Button {
                                vm.subCategory = category
                            } label: {
                                Text(category.rawValue)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(vm.subCategory == category ? Color.accentColor : Color(.systemGray6))
                                    .foregroundStyle(vm.subCategory == category ? .white : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }

                Divider()

                // 店名
                VStack(alignment: .leading, spacing: 12) {
                    Text("お店の名前は？")
                        .font(.title3.bold())

                    TextField("店名を入力...", text: $vm.storeName)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: vm.storeName) { _, newValue in
                            Task { await vm.searchStore(query: newValue) }
                        }

                    if !vm.storeSearchResults.isEmpty {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(vm.storeSearchResults.prefix(4), id: \.self) { item in
                                Button {
                                    vm.selectStore(item)
                                } label: {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.name ?? "").font(.body)
                                        Text([item.placemark.thoroughfare, item.placemark.locality]
                                            .compactMap { $0 }.joined(separator: " "))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(10)
                                }
                                Divider()
                            }
                        }
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .shadow(radius: 2)
                    }

                    if !vm.address.isEmpty {
                        Label(vm.address, systemImage: "mappin")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Button("次へ") { onNext() }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!vm.canProceedStep1)
                    .padding(.top, 8)
            }
            .padding()
        }
    }
}
