import SwiftUI

struct ContentView: View {
    @State private var showRecordInput = false

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView {
                HomeView()
                    .tabItem {
                        Label("ホーム", systemImage: "house.fill")
                    }

                MapView()
                    .tabItem {
                        Label("マップ", systemImage: "map.fill")
                    }

                // FABのプレースホルダー（タブとして空ビューを置く）
                Color.clear
                    .tabItem {
                        Label("", systemImage: "plus")
                    }

                AnalysisView()
                    .tabItem {
                        Label("分析", systemImage: "chart.bar.fill")
                    }

                FriendView()
                    .tabItem {
                        Label("フレンド", systemImage: "person.2.fill")
                    }
            }

            // 中央FABボタン（タブバーの上に重ねる）
            Button {
                showRecordInput = true
            } label: {
                Image(systemName: "plus")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.accentColor)
                    .clipShape(Circle())
                    .shadow(radius: 4)
            }
            .offset(y: -24)
        }
        .sheet(isPresented: $showRecordInput) {
            RecordInputFlowView()
        }
    }
}
