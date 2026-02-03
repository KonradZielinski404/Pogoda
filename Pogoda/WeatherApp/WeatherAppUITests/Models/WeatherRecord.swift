import Foundation
import SwiftData

@Model
final class WeatherRecord {
    var city: String
    var temperature: Double
    var date: Date
    var weatherDescription: String
    var isExtremeTemp: Bool
    var latitude: Double
    var longtitude: Double
    var weatherIcon: String
    
    init(city: String, temperature: Double, date: Date, weatherDescription: String, isExtremeTemp: Bool, latitude: Double, longtitude: Double, weatherIcon: String) {
        self.city = city
        self.temperature = temperature
        self.date = date
        self.weatherDescription = weatherDescription
        self.isExtremeTemp = isExtremeTemp
        self.latitude = latitude
        self.longtitude = longtitude
        self.weatherIcon = weatherIcon
    }
}
