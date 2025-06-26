import SwiftUI

struct FiveDayForecastItem: Identifiable {
    let id = UUID()
    let date: String
    let temperature: Double
}

struct DetailsScreen: View {
    let cityName: String
    @State private var forecastItems: [FiveDayForecastItem] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("5-Day Forecast for \(cityName.capitalized)")
                .font(.title)
                .padding()

            if forecastItems.isEmpty {
                Text("Loading forecast...")
                    .padding()
            } else {
                ForEach(forecastItems) { item in
                    VStack(alignment: .leading) {
                        Text("Date: \(item.date)")
                        Text("Temp: \(String(format: "%.1f", item.temperature))°C")
                    }
                    .padding(.horizontal)
                }
            }

            Spacer()
            
            Text("Login To App").font(.headline).foregroundColor(.blue)
            Spacer()

            Text("User Name").font(.headline).foregroundColor(.gray).padding()
            
            TextField("User Name", text: .constant("")).padding()
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(style: StrokeStyle(lineWidth: 2, dash: [2])).padding(.horizontal))
            Spacer()

            Text("Password").font(.headline).foregroundColor(.gray)
            
            TextField("Password", text: .constant("")).padding()
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(style: StrokeStyle(lineWidth: 2, dash: [2])).padding(.horizontal))

            
//            TextField("Search", text: $cityName)
//                .padding()
//                .overlay(
//                    RoundedRectangle(cornerRadius: 8)
//                        .stroke(Color.blue, lineWidth: 2)
//                )
//                .padding(.horizontal)
//
//            
            
        }
        .onAppear {
            fetchFiveDayForecast(for: cityName)
        }
    }

    func fetchFiveDayForecast(for city: String) {
        let apiKey = "6c68a17d9b182868b79065916bb3ad1d"
        let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let url = URL(string: "https://api.openweathermap.org/data/2.5/forecast?q=\(encodedCity)&appid=\(apiKey)&units=metric")!

        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data else { return }
            if let decoded = try? JSONDecoder().decode(ForecastResponse.self, from: data) {
                let grouped = Dictionary(grouping: decoded.list) { $0.dt_txt.prefix(10) }
                let dailyForecasts = grouped.compactMap { (key, values) -> FiveDayForecastItem? in
                    guard let first = values.first else { return nil }
                    return FiveDayForecastItem(date: String(key), temperature: first.main.temp)
                }.sorted { $0.date < $1.date }

                DispatchQueue.main.async {
                    self.forecastItems = Array(dailyForecasts.prefix(5))
                }
            }
        }.resume()
        
    }
}

