import SwiftUI
import SwiftData

struct RecapView: View {
    @State var recommendationsVM: RecommendationsViewModel
    @Query private var storedSongs: [LibraryModel]
    @State private var vm = RecapViewModel()
    @State private var animateItems = false
    
    var body: some View {
        ZStack {
            Image(.raBackground)
                .resizable()
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 35) {
                    VStack(alignment: .leading, spacing: 25) {
                        Text("Tu as aimé...")
                            .font(.custom("Outfit-Bold", size: 32))
                            .foregroundStyle(.white)
                            .padding(.horizontal)
                        
                        ForEach(0..<vm.cards.count, id: \.self) { index in
                            let card = vm.cards[index]
                            
                            HStack {
                                if index % 2 != 0 { Spacer() }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    AsyncImage(url: card.song.artworkUrl100) { image in
                                        image
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                    } placeholder: {
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color.white.opacity(0.1))
                                    }
                                    .frame(width: 140, height: 140)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .saturation(card.isRejected ? 0.0 : 1.0)
                                    .opacity(card.isRejected ? 0.4 : 1.0)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(card.song.trackName)
                                            .font(.custom("Outfit-Bold", size: 16))
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        
                                        Text(card.song.artistName)
                                            .font(.custom("Outfit-Regular", size: 13))
                                            .foregroundStyle(.white.opacity(0.6))
                                            .lineLimit(1)
                                    }
                                    .opacity(card.isRejected ? 0.4 : 1.0)
                                }
                                .frame(width: 140)
                                
                                if index % 2 == 0 { Spacer() }
                            }
                            .padding(.horizontal, 40)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 25) {
                        Text("Tu as recommandé...")
                            .font(.custom("Outfit-Bold", size: 32))
                            .foregroundStyle(.white)
                            .padding(.horizontal)
                            .opacity(animateItems ? 1 : 0)
                            .offset(y: animateItems ? 0 : 20)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1), value: animateItems)
                        
                        ForEach(0..<vm.cards.count, id: \.self) { index in
                            let card = vm.cards[index]
                            
                            HStack {
                                if index % 2 != 0 { Spacer() }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    AsyncImage(url: card.song.artworkUrl100) { image in
                                        image
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                    } placeholder: {
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color.white.opacity(0.1))
                                    }
                                    .frame(width: 140, height: 140)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .saturation(card.isRejected ? 0.0 : 1.0)
                                    .opacity(card.isRejected ? 0.4 : 1.0)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(card.song.trackName)
                                            .font(.custom("Outfit-Bold", size: 16))
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        
                                        Text(card.song.artistName)
                                            .font(.custom("Outfit-Regular", size: 13))
                                            .foregroundStyle(.white.opacity(0.6))
                                            .lineLimit(1)
                                    }
                                    .opacity(card.isRejected ? 0.4 : 1.0)
                                }
                                .frame(width: 140)
                                .opacity(animateItems ? 1 : 0)
                                .offset(y: animateItems ? 0 : 30)
                                .animation(
                                    .spring(response: 0.6, dampingFraction: 0.7)
                                    .delay(0.2 + Double(index) * 0.15),
                                    value: animateItems
                                )
                                
                                if index % 2 == 0 { Spacer() }
                            }
                            .padding(.horizontal, 40)
                        }
                    }
                    
                    NavigationLink {
                        LibraryView()
                    } label: {
                        Text("Terminer mon Récap")
                            .font(.custom("Outfit-Bold", size: 16))
                            .foregroundStyle(.purpleChord)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .padding(.horizontal)
                    }
                    .padding(.bottom, 30)
                }
                .padding(.top, 30)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            vm.prepareRecap(from: recommendationsVM)
            UserDefaults.standard.set(Date(), forKey: "lastRecapDate")
            withAnimation {
                animateItems = true
            }
        }
    }
}
#Preview {
    NavigationStack {
        RecapView(recommendationsVM: RecommendationsViewModel())
    }
}
