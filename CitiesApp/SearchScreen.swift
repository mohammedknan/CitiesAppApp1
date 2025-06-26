import SwiftUI

struct ForecastItem: Identifiable {
    let id = UUID()
    let dateText: String
    let temp: Double
}

struct SearchScreen: View {
    @State private var cityName: String = ""
    @State private var currentTemp: Double?
    @State private var minTemp: Double?
    @State private var maxTemp: Double?
    @State private var forecast: [ForecastItem] = []

    init(initialCity: String? = nil) {
        _cityName = State(initialValue: initialCity ?? "")
    }

    var body: some View {
        VStack(spacing: 20) {
            TextField("Search", text: $cityName)
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.blue, lineWidth: 2)
                )
                .padding(.horizontal)

            Button("Show Data ") {
                fetchWeatherData(for: cityName)
                saveCity(cityName)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
            .padding(.horizontal)

            NavigationLink(destination: DetailsScreen(cityName: cityName)) {
                Text("GO TO DETAILS")
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal)

            if let current = currentTemp, let min = minTemp, let max = maxTemp {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Forecast for \(cityName.capitalized)")
                        .font(.headline)
                    Text("Current :")
                    Text("Temp: \(String(format: "%.1f", current))°C")
                    Text("Min Temp: \(String(format: "%.1f", min))°C")
                    Text("Max Temp: \(String(format: "%.1f", max))°C")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
            }

            if !forecast.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Forecast :")
                        .font(.headline)

                    ForEach(forecast) { item in
                        VStack(alignment: .leading) {
                            Text("Date and Time: \(item.dateText)")
                            Text("Temp: \(String(format: "%.2f", item.temp))°C")
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
            }

            Spacer()
        }
        .navigationTitle("SearchScreen")
    }

    func fetchWeatherData(for city: String) {
        let apiKey = "6c68a17d9b182868b79065916bb3ad1d"
        let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

        let currentURL = URL(string: "https://api.openweathermap.org/data/2.5/weather?q=\(encodedCity)&appid=\(apiKey)&units=metric")!

        URLSession.shared.dataTask(with: currentURL) { data, _, _ in
            if let data = data {
                if let decoded = try? JSONDecoder().decode(CurrentWeatherResponse.self, from: data) {
                    DispatchQueue.main.async {
                        self.currentTemp = decoded.main.temp
                        self.minTemp = decoded.main.temp_min
                        self.maxTemp = decoded.main.temp_max
                    }
                }
            }
        }.resume()

        let forecastURL = URL(string: "https://api.openweathermap.org/data/2.5/forecast?q=\(encodedCity)&appid=\(apiKey)&units=metric")!

        URLSession.shared.dataTask(with: forecastURL) { data, _, _ in
            if let data = data {
                if let decoded = try? JSONDecoder().decode(ForecastResponse.self, from: data) {
                    DispatchQueue.main.async {
                        self.forecast = decoded.list.prefix(2).map {
                            ForecastItem(dateText: $0.dt_txt, temp: $0.main.temp)
                        }
                    }
                }
            }
        }.resume()
    }

    func saveCity(_ city: String) {
        guard !city.isEmpty else { return }
        var cities = UserDefaults.standard.stringArray(forKey: "SavedCities") ?? []
        if !cities.contains(city) {
            cities.append(city)
            UserDefaults.standard.setValue(cities, forKey: "SavedCities")
        }
    }
}

struct CurrentWeatherResponse: Decodable {
    let main: CurrentMain
}

struct CurrentMain: Decodable {
    let temp: Double
    let temp_min: Double
    let temp_max: Double
}

struct ForecastResponse: Decodable {
    let list: [ForecastEntry]
}

struct ForecastEntry: Decodable {
    let dt_txt: String
    let main: ForecastMain
}

struct ForecastMain: Decodable {
    let temp: Double
}

