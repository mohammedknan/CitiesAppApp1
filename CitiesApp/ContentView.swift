import SwiftUI

struct ContentView: View {
    @State private var savedCities: [String] = UserDefaults.standard.stringArray(forKey: "SavedCities") ?? []

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Spacer()

                NavigationLink(destination: SearchScreen()) {
                    Text("Go to SearchScreen")
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding(.horizontal)

                
                
                if !savedCities.isEmpty {
                    ForEach(savedCities, id: \.self) { city in
                        NavigationLink(destination: SearchScreen(initialCity: city)) {
                            Text(city)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                                .shadow(radius: 2)
                                .padding(.horizontal)
                        }
                    }
                } else {
                    Text("No saved cities yet.")
                        .foregroundColor(.gray)
                }

                
                
                Spacer()

                Button(action: {
                    savedCities.removeAll()
                    UserDefaults.standard.removeObject(forKey: "SavedCities")
                }) {
                    Text("Clear Cities")
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.red)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .onAppear {
                savedCities = UserDefaults.standard.stringArray(forKey: "SavedCities") ?? []
            }
            .navigationTitle("HomeScreen")
        }
    }
}
