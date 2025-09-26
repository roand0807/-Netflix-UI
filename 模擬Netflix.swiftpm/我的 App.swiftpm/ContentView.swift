import SwiftUI

// MARK: - 模型
struct TitleItem: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var imageName: String?
    var detail: String = "我有點懶得找電影簡介，所以就看看就好，順便讓我湊湊字數這樣子。上次上課看到Peter小時候我覺得很可愛，那個誰比較可愛的複選題我覺得很好笑～～"
}

class MyListStore: ObservableObject {
    @Published var saved: [TitleItem] = []
    
    func toggle(item: TitleItem) {
        if let index = saved.firstIndex(of: item) {
            saved.remove(at: index)
        } else {
            saved.append(item)
        }
    }
    
    func contains(_ item: TitleItem) -> Bool {
        saved.contains(item)
    }
}

// MARK: - 主畫面
struct ContentView: View {
    @StateObject private var myList = MyListStore()
    
    var body: some View {
        NavigationStack {
            TabView {
                HomeView(myList: myList)
                    .tabItem { Label("Home", systemImage: "house.fill") }
                
                MyListView(myList: myList)
                    .tabItem { Label("My List", systemImage: "star.fill") }
            }
            .navigationDestination(for: TitleItem.self) { item in
                TitleDetailView(item: item, myList: myList)
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - 首頁
struct HomeView: View {
    @ObservedObject var myList: MyListStore
    
    // 假資料
    let top10Items: [TitleItem] = (1...10).map {
        TitleItem(title: "Top10-\($0)", imageName: "top10_\($0)")
    }
    let animeItems: [TitleItem] = (1...6).map {
        TitleItem(title: "Anime-\($0)", imageName: "anime_\($0)")
    }
    let dramaItems: [TitleItem] = (1...6).map {
        TitleItem(title: "Drama-\($0)", imageName: "drama_\($0)")
    }
    let westernItems: [TitleItem] = (1...5).map {
        TitleItem(title: "Game-\($0)", imageName: "game_\($0)")
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // 🔝 上方工具列
                TopBarView()
                
                // 首頁大圖
                FeaturedHeaderView(
                    imageName: "featured_header",
                    title: "請叫我總監",
                    subtitle: "Swoonworthy • Inspiring • Drama",
                    myList: myList
                )
                
                // Top10 區塊
                Top10Row(title: "Top 10 TV Shows in Taiwan Today", items: top10Items)
                
                // 動漫推薦
                PosterRow(title: "Because you liked Dragon Ball Z", items: animeItems)
                
                // 戲劇推薦
                PosterRow(title: "Because you watched Find Yourself", items: dramaItems)
                
                // Western Movies（Game 區塊改名）
                PosterRow(title: "Western Movies", items: westernItems)
            }
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(Color.black.ignoresSafeArea())
    }
}

// MARK: - 上方工具列
struct TopBarView: View {
    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("For BING HONG")
                    .font(.title3.bold())
                    .foregroundColor(.white)
                
                Spacer()
                
                HStack(spacing: 22) {
                    Image(systemName: "airplayvideo")
                        .font(.title3)
                        .foregroundColor(.white)
                    Image(systemName: "arrow.down.to.line")
                        .font(.title3)
                        .foregroundColor(.white)
                    Image(systemName: "magnifyingglass")
                        .font(.title3)
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal)
            
            HStack(spacing: 12) {
                PillButton(title: "Shows")
                PillButton(title: "Movies")
                HStack(spacing: 6) {
                    Text("Categories")
                    Image(systemName: "chevron.down")
                        .font(.caption2)
                }
                .font(.subheadline.bold())
                .foregroundColor(.white)
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
                .background(.ultraThinMaterial.opacity(0.25))
                .clipShape(Capsule())
            }
            .padding(.horizontal)
        }
        .padding(.top, 6)
    }
}

// MARK: - 膠囊按鈕
struct PillButton: View {
    var title: String
    var body: some View {
        Button {
            // 可加動作
        } label: {
            Text(title)
                .font(.subheadline.bold())
                .foregroundColor(.white)
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
                .background(.ultraThinMaterial.opacity(0.25))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Featured Header
struct FeaturedHeaderView: View {
    var imageName: String
    var title: String
    var subtitle: String
    @ObservedObject var myList: MyListStore
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 320)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [.black.opacity(0.65), .clear, .black.opacity(0.9)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
            
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))
                
                HStack(spacing: 14) {
                    Button {
                        // Play
                    } label: {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("Play")
                        }
                        .font(.headline)
                        .foregroundStyle(.black)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 22)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    
                    Button {
                        let item = TitleItem(title: title, imageName: imageName)
                        myList.toggle(item: item)
                    } label: {
                        HStack {
                            Image(systemName: "plus")
                            Text("My List")
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 18)
                        .background(.ultraThinMaterial.opacity(0.25))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
            .padding(18)
        }
        .padding(.horizontal)
    }
}

// MARK: - Top10 Row
struct Top10Row: View {
    var title: String
    var items: [TitleItem]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(items.enumerated()), id: \.1.id) { index, item in
                        NavigationLink(value: item) {
                            ZStack(alignment: .bottomLeading) {
                                PosterCard(imageName: item.imageName)
                                Text("\(index + 1)")
                                    .font(.system(size: 58, weight: .black))
                                    .foregroundColor(.white)
                                    .shadow(radius: 5)
                                    .offset(x: -16, y: 6)
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Poster Row
struct PosterRow: View {
    var title: String
    var items: [TitleItem]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(items) { item in
                        NavigationLink(value: item) {
                            PosterCard(imageName: item.imageName)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Poster Card
struct PosterCard: View {
    var imageName: String?
    
    var body: some View {
        if let imageName = imageName {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 120, height: 180)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        } else {
            Color.gray
                .frame(width: 120, height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

// MARK: - 我的片單
struct MyListView: View {
    @ObservedObject var myList: MyListStore
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if myList.saved.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "star")
                        .font(.largeTitle)
                        .foregroundColor(.white.opacity(0.6))
                    Text("Your list is empty")
                        .foregroundColor(.gray)
                        .padding(.top, 4)
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
                        ForEach(myList.saved) { item in
                            NavigationLink(value: item) {
                                PosterCard(imageName: item.imageName)
                                    .frame(height: 170)
                            }
                        }
                    }
                    .padding()
                }
            }
        }
    }
}

// MARK: - 詳細頁
struct TitleDetailView: View {
    var item: TitleItem
    @ObservedObject var myList: MyListStore
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 16) {
                    if let imageName = item.imageName {
                        Image(imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 260)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    } else {
                        Color.gray.frame(height: 250)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    Text(item.title)
                        .font(.title.bold())
                        .foregroundColor(.white)
                    
                    Text(item.detail)
                        .foregroundColor(.white.opacity(0.85))
                        .font(.callout)
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal)
                    
                    Button {
                        myList.toggle(item: item)
                    } label: {
                        Text(myList.contains(item) ? "Remove from My List" : "Add to My List")
                            .bold()
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(myList.contains(item) ? Color.red : Color.blue)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
        }
    }
}
