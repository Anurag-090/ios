import SwiftUI
import MapKit

@main
struct TravelApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            HotelBookingView()
                .tabItem {
                    Label("Hotels", systemImage: "bed.double.fill")
                }
            
            MapView()
                .tabItem {
                    Label("Map", systemImage: "map.fill")
                }
            
            TemperatureView()
                .tabItem {
                    Label("Weather", systemImage: "thermometer.sun.fill")
                }
            
            CurrencyConverterView()
                .tabItem {
                    Label("Currency", systemImage: "dollarsign.circle.fill")
                }
        }
    }
}

// MARK: - Hotel Booking View
struct HotelBookingView: View {
    @State private var searchText = ""
    @State private var checkInDate = Date()
    @State private var checkOutDate = Date().addingTimeInterval(86400)
    @State private var guests = 2
    
    let hotels = [
        Hotel(name: "Grand Plaza Hotel", location: "New York", price: 250, rating: 4.5, image: "building.2.fill"),
        Hotel(name: "Seaside Resort", location: "Miami", price: 180, rating: 4.2, image: "house.fill"),
        Hotel(name: "Mountain View Lodge", location: "Colorado", price: 150, rating: 4.7, image: "mountain.2.fill"),
        Hotel(name: "City Center Inn", location: "Chicago", price: 120, rating: 4.0, image: "building.fill")
    ]
    
    var body: some View {
        NavigationView {
            VStack {
                VStack(spacing: 15) {
                    TextField("Search destination", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal)
                    
                    HStack {
                        DatePicker("Check-in", selection: $checkInDate, displayedComponents: .date)
                        DatePicker("Check-out", selection: $checkOutDate, displayedComponents: .date)
                    }
                    .padding(.horizontal)
                    
                    Stepper("Guests: \(guests)", value: $guests, in: 1...10)
                        .padding(.horizontal)
                }
                .padding(.vertical)
                .background(Color(.systemGray6))
                
                ScrollView {
                    LazyVStack(spacing: 15) {
                        ForEach(hotels) { hotel in
                            HotelCard(hotel: hotel)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Hotel Booking")
        }
    }
}

struct Hotel: Identifiable {
    let id = UUID()
    let name: String
    let location: String
    let price: Int
    let rating: Double
    let image: String
}

struct HotelCard: View {
    let hotel: Hotel
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: hotel.image)
                .font(.system(size: 50))
                .foregroundColor(.blue)
                .frame(width: 80, height: 80)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(hotel.name)
                    .font(.headline)
                Text(hotel.location)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text(String(format: "%.1f", hotel.rating))
                        .font(.subheadline)
                }
            }
            
            Spacer()
            
            VStack {
                Text("$\(hotel.price)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                Text("per night")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(radius: 3)
    }
}

// MARK: - Map View
struct MapView: View {
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40.7128, longitude: -74.0060),
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )
    
    let locations = [
        Location(name: "Grand Plaza Hotel", coordinate: CLLocationCoordinate2D(latitude: 40.7128, longitude: -74.0060)),
        Location(name: "Central Park", coordinate: CLLocationCoordinate2D(latitude: 40.7829, longitude: -73.9654)),
        Location(name: "Times Square", coordinate: CLLocationCoordinate2D(latitude: 40.7580, longitude: -73.9855))
    ]
    
    var body: some View {
        NavigationView {
            VStack {
                Map(coordinateRegion: $region, annotationItems: locations) { location in
                    MapMarker(coordinate: location.coordinate, tint: .red)
                }
                .frame(height: 400)
                
                List(locations) { location in
                    HStack {
                        Image(systemName: "mappin.circle.fill")
                            .foregroundColor(.red)
                        Text(location.name)
                    }
                }
            }
            .navigationTitle("Nearby Places")
        }
    }
}

struct Location: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
}

// MARK: - Temperature View
struct TemperatureView: View {
    @State private var city = "New York"
    @State private var temperature = 72
    @State private var isCelsius = false
    
    let cities = ["New York", "Miami", "Chicago", "Los Angeles", "Seattle"]
    
    var displayTemp: Int {
        isCelsius ? Int((Double(temperature) - 32) * 5/9) : temperature
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Picker("Select City", selection: $city) {
                    ForEach(cities, id: \.self) { city in
                        Text(city)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .padding()
                
                VStack(spacing: 10) {
                    Image(systemName: temperature > 75 ? "sun.max.fill" : temperature > 50 ? "cloud.sun.fill" : "cloud.fill")
                        .font(.system(size: 100))
                        .foregroundColor(temperature > 75 ? .orange : .blue)
                    
                    Text("\(displayTemp)°")
                        .font(.system(size: 80, weight: .thin))
                    
                    Text(city)
                        .font(.title)
                        .foregroundColor(.gray)
                }
                .padding()
                
                Toggle(isCelsius ? "Celsius" : "Fahrenheit", isOn: $isCelsius)
                    .padding(.horizontal, 40)
                
                VStack(alignment: .leading, spacing: 15) {
                    WeatherDetail(icon: "humidity.fill", label: "Humidity", value: "65%")
                    WeatherDetail(icon: "wind", label: "Wind Speed", value: "12 mph")
                    WeatherDetail(icon: "eye.fill", label: "Visibility", value: "10 mi")
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(15)
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("Weather")
        }
    }
}

struct WeatherDetail: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 30)
            Text(label)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
}

// MARK: - Currency Converter View
struct CurrencyConverterView: View {
    @State private var amount = ""
    @State private var fromCurrency = "USD"
    @State private var toCurrency = "EUR"
    
    let currencies = ["USD", "EUR", "GBP", "JPY", "CAD", "AUD", "CHF", "CNY"]
    let exchangeRates: [String: Double] = [
        "USD": 1.0,
        "EUR": 0.92,
        "GBP": 0.79,
        "JPY": 149.50,
        "CAD": 1.36,
        "AUD": 1.53,
        "CHF": 0.88,
        "CNY": 7.24
    ]
    
    var convertedAmount: Double {
        guard let inputAmount = Double(amount) else { return 0 }
        let usdAmount = inputAmount / (exchangeRates[fromCurrency] ?? 1.0)
        return usdAmount * (exchangeRates[toCurrency] ?? 1.0)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("From")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        HStack {
                            TextField("Amount", text: $amount)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            Picker("", selection: $fromCurrency) {
                                ForEach(currencies, id: \.self) { currency in
                                    Text(currency)
                                }
                            }
                            .pickerStyle(MenuPickerStyle())
                        }
                    }
                    
                    Button(action: {
                        let temp = fromCurrency
                        fromCurrency = toCurrency
                        toCurrency = temp
                    }) {
                        Image(systemName: "arrow.up.arrow.down.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.blue)
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("To")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        HStack {
                            Text(String(format: "%.2f", convertedAmount))
                                .font(.title2)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                            
                            Picker("", selection: $toCurrency) {
                                ForEach(currencies, id: \.self) { currency in
                                    Text(currency)
                                }
                            }
                            .pickerStyle(MenuPickerStyle())
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(15)
                .shadow(radius: 3)
                .padding()
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("Exchange Rates (vs USD)")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(currencies, id: \.self) { currency in
                                HStack {
                                    Text(currency)
                                        .fontWeight(.semibold)
                                    Spacer()
                                    Text(String(format: "%.4f", exchangeRates[currency] ?? 0))
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                Spacer()
            }
            .navigationTitle("Currency Converter")
        }
    }
}
