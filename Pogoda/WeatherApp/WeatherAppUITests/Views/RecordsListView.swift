import SwiftUI
import SwiftData

struct RecordsListView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort:\WeatherRecord.date, order: .reverse) private var records: [WeatherRecord]
    
    var body: some View {
        NavigationStack {
            ZStack {
                if records.isEmpty {
                    emptyStateView
                } else {
                    recordsList
                }
            }
            .navigationTitle("Zapisane pomiary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Zamknij") {
                        dismiss()
                    }
                }
                
                if !records.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(role: .destructive) {
                            deleteAllRecords()
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "cloud.rain")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            Text("Brak zapisanych pomiarów")
                .font(.title2)
                .foregroundColor(.gray)
            Text("Wyszukaj pogodę i zapisz ciekawe pomiary!")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }
    
    private var recordsList: some View {
        List {
            statisticsSection
            
            ForEach(records) { record in
                RecordRow(record: record)
            }
            .onDelete(perform: deleteRecords)
        }
    }
    private var statisticsSection: some View {
        Section("Statystyki") {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Wszystkich pomiarów:")
                    Spacer()
                    Text("\(records.count)")
                        .bold()
                }
                
                HStack {
                    Text("Ekstremalnych:")
                    Spacer()
                    Text("\(records.filter { $0.isExtremeTemp }.count)")
                        .bold()
                        .foregroundColor(.red)
                }
                
                if let highest = records.max(by: { $0.temperature < $1.temperature}) {
                    HStack {
                        Text("Najwyższa temp:")
                        Spacer()
                        Text("\(Int(highest.temperature))°C w \(highest.city)")
                            .bold()
                            .foregroundColor(.orange)
                    }
                }
                if let lowest = records.min(by: { $0.temperature < $1.temperature }) {
                    HStack {
                        Text("Najniżssza temp:")
                        Spacer()
                        Text("\(Int(lowest.temperature))°C w \(lowest.city)")
                            .bold()
                            .foregroundColor(.blue)
                    }
                }
            }
        }
    }
    private func deleteRecords(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(records[index])
        }
    }
    
    private func deleteAllRecords() {
        for record in records {
            modelContext.delete(record)
        }
    }
}

struct RecordRow: View {
    let record: WeatherRecord
    
    var body: some View {
        HStack {
            Text(weatherEmoji)
                .font(.system(size:40))
            
            VStack(alignment: .leading, spacing: 5) {
                Text(record.city)
                    .font(.headline)
                
                Text(record.weatherDescription.capitalized)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text("\(Int(record.temperature))°C")
                    .font(.title2)
                    .bold()
                    .foregroundColor(temperatureColor)
                
                if record.isExtremeTemp {
                    Text("EKSTREMALNA")
                        .font(.caption2)
                        .bold()
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.red)
                        .cornerRadius(5)
                }
            }
        }
        
        .padding(.vertical, 5)
    }
    
    private var weatherEmoji: String {
        if record.weatherDescription.contains("słonecz") {
            return "☀️"
        } else if record.weatherDescription.contains("deszcz") {
            return "🌧️"
        } else if record.weatherDescription.contains("śnieg") {
            return "❄️"
        } else if record.weatherDescription.contains("chmur") {
            return "☁️"
        } else if record.weatherDescription.contains("burz") {
            return "⛈️"
        }
        return "🌤️"
    }
    
    private var temperatureColor: Color {
        if record.temperature > 30 {
            return .red
        } else if record.temperature < 0 {
            return .blue
        } else if record.temperature > 20 {
            return .orange
        } else {
            return .primary
        }
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "pl_PL")
        return formatter.string(from: record.date)
    }
}

#Preview{
    RecordsListView()
        .modelContainer(for: WeatherRecord.self)
}
