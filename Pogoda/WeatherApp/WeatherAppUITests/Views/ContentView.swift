import SwiftUI
import SwiftData
internal import _LocationEssentials

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var records: [WeatherRecord]
    
    @State private var cityName = ""
    @State private var weatherData: WeatherResponse?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingSavedRecords = false
    
    private let weatherService = WeatherService()
    
    @StateObject private var locationManager = LocationManager()
    
    var body: some View {
        NavigationStack {
            ZStack {
                backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        searchSection
                        
                        if let weather = weatherData {
                            weatherInfoSection(weather: weather)
                            
                            saveButton(weather: weather)
                        }
                        
                        if let error = errorMessage {
                            errorView(message: error)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Pogoda")
            .navigationBarTitleDisplayMode(.large)
            .toolbar{
                ToolbarItem(placement: .navigationBarTrailing){
                    Button {
                        showingSavedRecords = true
                    } label: {
                        Image(systemName: "list.bullet")
                    }
                }
            }
            .sheet(isPresented: $showingSavedRecords) {
                RecordsListView()
            }
            .onAppear {
                locationManager.requestLocation()
            }
            .onChange(of: locationManager.location?.latitude) { oldValue, newValue in
                if locationManager.location != nil {
                    Task {
                        await loadWeatherForCurrentLocation()
                    }
                }
            }
        }
    }
    private var searchSection: some View {
        HStack {
            TextField("Wpisz miejsce", text: $cityName)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
            
            Button {
                Task {
                    await searchWeather()
                }
            } label: {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.white)
                }
            }
            .padding(10)
            .background(Color.blue)
            .cornerRadius(8)
            .disabled(cityName.isEmpty || isLoading)
        }
    }
    private func weatherInfoSection(weather: WeatherResponse) -> some View {
        VStack(spacing: 15) {
            Text(weather.name)
                .font(.system(size: 40, weight: .medium))
                .foregroundColor(.white)
            Text(weatherEmoji(for: weather.weather.first?.main ?? "Clear"))
                .font(.system(size: 80))
            Text("\(Int(weather.main.temp))°C")
                .font(.system(size: 70, weight: .thin))
                .foregroundColor(.white)
            Text(weather.weather.first?.description.capitalized ?? "")
                .font(.title3)
                .foregroundColor(.white.opacity(0.9))
            HStack(spacing: 30) {
                weatherDetail(icon: "thermometer", value: "Odczuwalna: \(Int(weather.main.feelsLike))°C")
                weatherDetail(icon: "wind", value: "Wiatr: \(Int(weather.wind.speed)) m/s")
                weatherDetail(icon: "humidity", value: "Wilgotność: \(weather.main.humidity)%")
            }
            .padding()
            .background(Color.white.opacity(0.2))
            .cornerRadius(15)
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(20)
    }
    
    private func weatherDetail(icon: String, value: String) -> some View {
        VStack{
            Image(systemName: icon)
                .font(.title2)
            Text(value)
                .font(.caption)
        }
        .foregroundColor(.white)
    }
    
    private func saveButton(weather: WeatherResponse) -> some View {
        Button {
            saveWeatherRecord(weather: weather)
        } label: {
            HStack {
                Image(systemName: "bookmark.fill")
                Text("Zapisz ten pomiar")
            }
            .font(.headline)
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(isExtremeTemperature(weather.main.temp) ? Color.red : Color.green)
            .cornerRadius(15)
        }
    }
    private func errorView(message: String) -> some View {
        Text(message)
            .foregroundColor(.white)
            .padding()
            .background(Color.red.opacity(0.8))
            .cornerRadius(10)
    }
    
    private var backgroundGradient: LinearGradient {
        if let weather = weatherData {
            return gradientForWeather(weather.weather.first?.main ?? "Clear")
        }
        return LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    private func searchWeather() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let weather = try await weatherService.fetchWeather(for: cityName)
            weatherData = weather
        } catch {
            errorMessage = "Nie udało się pobrać pogody. Sprawdź nazwę miasta."
        }
        
        isLoading = false
    }
    
    private func saveWeatherRecord(weather: WeatherResponse) {
        let record = WeatherRecord(
            city: weather.name,
            temperature: weather.main.temp,
            date: Date(),
            weatherDescription: weather.weather.first?.description ?? "",
            isExtremeTemp: isExtremeTemperature(weather.main.temp),
            latitude: weather.coord.lat,
            longtitude: weather.coord.lon,
            weatherIcon: weather.weather.first?.icon ?? ""
        )
        
        modelContext.insert(record)
        
        errorMessage = "Zapisano pomiar!"
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            errorMessage = nil
        }
    }
    
    private func isExtremeTemperature(_ temp: Double) -> Bool {
        return temp > 30 || temp < 0
    }
    
    private func weatherEmoji(for condition: String) -> String {
        switch condition {
        case "Clear": return "☀️"
        case "Clouds": return "☁️"
        case "Rain": return "🌧️"
        case "Snow": return "❄️"
        case "Thunderstorm": return "⛈️"
        case "Drizzle": return "🌦️"
        case "Mist", "Fog": return "🌫️"
        default: return "🌤️"
        }
    }
    
    private func gradientForWeather(_ condition: String) -> LinearGradient {
        switch condition {
        case "Clear":
            return LinearGradient(colors: [.orange, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
        case "Clouds":
            return LinearGradient(colors: [.gray, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
        case "Rain", "Drizzle":
            return LinearGradient(colors: [.blue, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
        case "Snow":
            return LinearGradient(colors: [.white, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
        default:
            return LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
    private func loadWeatherForCurrentLocation() async {
         // Czekamy aż lokalizacja będzie dostępna
         guard let location = locationManager.location else {
             // Jeśli nie ma lokalizacji, poproś o nią
             locationManager.requestLocation()
             return
         }
         
         isLoading = true
         errorMessage = nil
         
         do {
             let weather = try await weatherService.fetchWeather(
                 latitude: location.latitude,
                 longitude: location.longitude
             )
             weatherData = weather
             cityName = weather.name
         } catch {
             errorMessage = "Nie udało się pobrać pogody dla Twojej lokalizacji."
         }
         
         isLoading = false
     }
}
    
#Preview {
        ContentView()
            .modelContainer(for: WeatherRecord.self)
    }

