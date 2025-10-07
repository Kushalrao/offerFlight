//
//  ContentView.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            FlightSearchView()
                .tabItem {
                    Image(systemName: "airplane.departure")
                    Text("Flights")
                }
            
            ActivitySearchView()
                .tabItem {
                    Image(systemName: "map.circle")
                    Text("Activities")
                }
        }
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
}
