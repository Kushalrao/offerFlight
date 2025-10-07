//
//  FlightDateCard.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import SwiftUI

struct FlightDateCard: View {
    let flightOffer: FlightOffer
    let dictionaries: Dictionaries
    
    var body: some View {
        VStack(spacing: 12) {
            // Header with price
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Price")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(flightOffer.price.formattedPrice)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Image(systemName: "airplane")
                        .font(.title2)
                        .foregroundColor(.blue)
                    
                    Text("Flight")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Route information
            if let firstItinerary = flightOffer.itineraries.first,
               let firstSegment = firstItinerary.segments.first,
               let lastSegment = firstItinerary.segments.last {
                
                HStack(spacing: 16) {
                    // Origin
                    VStack(spacing: 4) {
                        Text(firstSegment.departure.iataCode)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text(airportName(for: firstSegment.departure.iataCode))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    Spacer()
                    
                    // Arrow
                    VStack(spacing: 4) {
                        Image(systemName: "arrow.right")
                            .font(.title3)
                            .foregroundColor(.blue)
                        
                        Text(flightOffer.oneWay ? "One Way" : "Round Trip")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    // Destination
                    VStack(spacing: 4) {
                        Text(lastSegment.arrival.iataCode)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text(airportName(for: lastSegment.arrival.iataCode))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
            }
            
            // Dates
            VStack(spacing: 8) {
                if let firstItinerary = flightOffer.itineraries.first,
                   let firstSegment = firstItinerary.segments.first {
                    
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(.blue)
                            .font(.caption)
                        
                        Text("Departure: \(formattedDateTime(firstSegment.departure.at))")
                            .font(.subheadline)
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                    
                    if flightOffer.itineraries.count > 1,
                       let returnItinerary = flightOffer.itineraries.last,
                       let returnSegment = returnItinerary.segments.first {
                        
                        HStack {
                            Image(systemName: "calendar.badge.clock")
                                .foregroundColor(.blue)
                                .font(.caption)
                            
                            Text("Return: \(formattedDateTime(returnSegment.departure.at))")
                                .font(.subheadline)
                                .foregroundColor(.primary)
                            
                            Spacer()
                        }
                    }
                }
            }
            
            // Flight details
            VStack(spacing: 8) {
                if let firstItinerary = flightOffer.itineraries.first {
                    HStack {
                        Text("Duration: \(firstItinerary.duration)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text("\(firstItinerary.segments.count) segment\(firstItinerary.segments.count == 1 ? "" : "s")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                HStack {
                    Text("Seats available: \(flightOffer.numberOfBookableSeats)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if flightOffer.instantTicketingRequired {
                        Text("Instant booking required")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.blue.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Helper Methods
    
        private func airportName(for code: String) -> String {
            if let location = dictionaries.locations[code] {
                return location.cityCode ?? code
            }
            return code
        }
    
    private func formattedDateTime(_ dateTimeString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        
        guard let date = formatter.date(from: dateTimeString) else {
            return dateTimeString
        }
        
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Preview

#Preview {
        let sampleFlightOffer = FlightOffer(
            id: "1",
            type: "flight-offer",
            source: "GDS",
            instantTicketingRequired: false,
            nonHomogeneous: false,
            oneWay: false,
            lastTicketingDate: "2025-10-15",
            lastTicketingDateTime: nil,
            numberOfBookableSeats: 9,
            itineraries: [
                Itinerary(
                    duration: "PT2H30M",
                    segments: [
                        Segment(
                            departure: FlightEndPoint(iataCode: "MAD", terminal: "1", at: "2025-10-15T10:00:00"),
                            arrival: FlightEndPoint(iataCode: "MUC", terminal: "2", at: "2025-10-15T12:30:00"),
                            carrierCode: "LH",
                            number: "1234",
                            aircraft: AircraftEquipment(code: "320"),
                            operating: nil,
                            duration: "PT2H30M",
                            id: "1",
                            numberOfStops: 0,
                            blacklistedInEU: false,
                            co2Emissions: nil
                        )
                    ]
                )
            ],
            price: ExtendedPrice(
                currency: "EUR",
                total: "180.00",
                base: "150.00",
                fees: nil,
                taxes: nil,
                refundableTaxes: nil,
                grandTotal: nil,
                billingCurrency: nil,
                margin: nil
            ),
            pricingOptions: PricingOptions(
                fareType: ["PUBLISHED"],
                includedCheckedBagsOnly: true,
                refundableFare: nil,
                noRestrictionFare: nil,
                noPenaltyFare: nil
            ),
            validatingAirlineCodes: ["LH"],
            travelerPricings: []
        )
    
        let sampleDictionaries = Dictionaries(
            locations: [
                "MAD": LocationValue(cityCode: "MAD", countryCode: "ES"),
                "MUC": LocationValue(cityCode: "MUC", countryCode: "DE")
            ],
            aircraft: nil,
            currencies: ["EUR": "Euro"],
            carriers: nil
        )
    
    return FlightDateCard(flightOffer: sampleFlightOffer, dictionaries: sampleDictionaries)
        .padding()
}
