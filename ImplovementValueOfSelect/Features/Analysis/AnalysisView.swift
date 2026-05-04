import SwiftUI
import Charts

struct AnalysisView: View {
    @Environment(AuthViewModel.self) private var authVM
    @State private var vm = AnalysisViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if vm.isLoading {
                    ProgressView()
                } else if vm.records.isEmpty {
                    ContentUnavailableView("データがありません", systemImage: "chart.bar")
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            overallSection
                            tagSection
                            behaviorSection
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("分析")
            .task {
                if let id = authVM.currentUserId { await vm.fetch(userId: id) }
            }
        }
    }

    // ジャンル別（MVP=全体平均）
    private var overallSection: some View {
        sectionCard("ジャンル別 満足度") {
            HStack {
                Text("飲食")
                Spacer()
                StarRatingView(rating: Int(vm.overallAverage.rounded()), size: 16)
                Text(String(format: "%.1f", vm.overallAverage))
                    .font(.headline)
            }
            Text("※他ジャンル追加で比較可能になります")
                .font(.caption2).foregroundStyle(.secondary)
        }
    }

    // タグ別満足度
    private var tagSection: some View {
        sectionCard("タグ別 満足度") {
            if vm.satisfactionByTag.isEmpty {
                Text("タグを選択した記録がありません")
                    .font(.caption).foregroundStyle(.secondary)
            } else {
                Chart(vm.satisfactionByTag, id: \.tag) { item in
                    BarMark(
                        x: .value("満足度", item.average),
                        y: .value("タグ", item.tag)
                    )
                    .foregroundStyle(Color.accentColor)
                    .annotation(position: .trailing) {
                        Text(String(format: "%.1f", item.average))
                            .font(.caption2)
                    }
                }
                .chartXScale(domain: 0...5)
                .frame(height: CGFloat(vm.satisfactionByTag.count) * 36)
            }
        }
    }

    // 行動パターン
    private var behaviorSection: some View {
        sectionCard("行動パターン") {
            HStack {
                Text("月平均")
                Spacer()
                Text(String(format: "%.1f回", vm.monthlyAverage))
                    .font(.headline)
            }
            Divider()
            Text("曜日別 件数").font(.caption).foregroundStyle(.secondary)
            Chart(vm.countByWeekday, id: \.weekday) { item in
                BarMark(
                    x: .value("曜日", item.weekday),
                    y: .value("件数", item.count)
                )
                .foregroundStyle(Color.accentColor)
            }
            .frame(height: 120)
        }
    }

    @ViewBuilder
    private func sectionCard<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.headline)
            content()
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
