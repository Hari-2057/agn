//
//  ContentView.swift
//  AGN APP
//
//  Created by Hari Preeth P on 05/01/26.
//

import SwiftUI
import SwiftData

private let logoAssetName = "JewelryLogo"

struct GoldJewelryLogoView: View {
    var body: some View {
        ZStack {
            // Black background
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.black)
                .frame(width: 280, height: 200)
            
            // Ornate gold oval frame
            Ellipse()
                .fill(
                    .linearGradient(
                        colors: [
                            Color(red: 0.95, green: 0.88, blue: 0.55),
                            Color(red: 0.85, green: 0.70, blue: 0.35),
                            Color(red: 0.75, green: 0.60, blue: 0.25),
                            Color(red: 0.90, green: 0.82, blue: 0.50)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 210, height: 150)
                .overlay(
                    Ellipse()
                        .stroke(
                            Color(red: 0.90, green: 0.82, blue: 0.50),
                            lineWidth: 6
                        )
                        .frame(width: 210, height: 150)
                )
                .overlay(
                    Ellipse()
                        .inset(by: 8)
                        .stroke(
                            Color(red: 0.95, green: 0.88, blue: 0.55).opacity(0.8),
                            lineWidth: 2
                        )
                        .frame(width: 194, height: 134)
                )
                .offset(y: 5)
            
            // Diamond at top
            DiamondShape()
                .fill(
                    .linearGradient(
                        colors: [
                            Color.white,
                            Color(red: 0.9, green: 0.9, blue: 0.9)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 18, height: 18)
                .offset(y: -65)
            
            // Sparkling stars (simplified as small circles)
            Group {
                Circle().fill(Color(red: 0.95, green: 0.88, blue: 0.55).opacity(0.7)).frame(width: 3, height: 3).offset(x: -60, y: -20)
                Circle().fill(Color(red: 0.95, green: 0.88, blue: 0.55).opacity(0.7)).frame(width: 3, height: 3).offset(x: 50, y: -30)
                Circle().fill(Color(red: 0.95, green: 0.88, blue: 0.55).opacity(0.7)).frame(width: 3, height: 3).offset(x: -40, y: 25)
                Circle().fill(Color(red: 0.95, green: 0.88, blue: 0.55).opacity(0.7)).frame(width: 3, height: 3).offset(x: 45, y: 20)
                Circle().fill(Color(red: 0.95, green: 0.88, blue: 0.55).opacity(0.7)).frame(width: 3, height: 3).offset(x: -20, y: -10)
                Circle().fill(Color(red: 0.95, green: 0.88, blue: 0.55).opacity(0.7)).frame(width: 3, height: 3).offset(x: 30, y: 10)
                Circle().fill(Color(red: 0.95, green: 0.88, blue: 0.55).opacity(0.7)).frame(width: 3, height: 3).offset(x: -50, y: 15)
                Circle().fill(Color(red: 0.95, green: 0.88, blue: 0.55).opacity(0.7)).frame(width: 3, height: 3).offset(x: 55, y: -15)
            }
            
            // "AGN" text in elegant gold
            VStack(spacing: 0) {
                Text("AGN")
                    .font(.system(size: 48, weight: .bold, design: .serif))
                    .kerning(8)
                    .foregroundColor(Color(red: 0.90, green: 0.82, blue: 0.50))
                    .shadow(color: Color(red: 0.90, green: 0.82, blue: 0.50).opacity(0.6), radius: 4, x: 0, y: -1)
                    .offset(y: 5)
                
                // "JEWELLERY" text below
                Text("JEWELLERY")
                    .font(.system(size: 16, weight: .semibold, design: .serif))
                    .kerning(3)
                    .foregroundColor(Color(red: 0.90, green: 0.82, blue: 0.50))
                    .shadow(color: Color(red: 0.90, green: 0.82, blue: 0.50).opacity(0.5), radius: 2, x: 0, y: -1)
                    .offset(y: 8)
            }
        }
        .padding(20)
    }
}

struct DiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let size = min(rect.width, rect.height) / 2
        
        path.move(to: CGPoint(x: center.x, y: center.y + size))
        path.addLine(to: CGPoint(x: center.x - size, y: center.y))
        path.addLine(to: CGPoint(x: center.x, y: center.y - size))
        path.addLine(to: CGPoint(x: center.x + size, y: center.y))
        path.closeSubpath()
        
        return path
    }
}

struct LogoView: View {
    var body: some View {
        Group {
            if let uiImage = UIImage(named: logoAssetName) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else {
                GoldJewelryLogoView()
            }
        }
        .frame(maxWidth: 200, maxHeight: 200)
        .padding()
        .accessibilityLabel("App Logo")
    }
}

struct ContentView: View {
    @State private var authManager = AuthenticationManager()

    var body: some View {
        Group {
            if authManager.isAuthenticated {
                if let user = authManager.currentUser, user.userRole == .owner {
                    OwnerView(authManager: authManager)
                } else {
                    WorkerView(authManager: authManager)
                }
            } else if let selectedRole = authManager.selectedRole {
                if selectedRole == .worker {
                    WorkerLoginView(authManager: authManager)
                } else {
                    OwnerLoginView(authManager: authManager)
                }
            } else {
                RoleSelectionView(selectedRole: $authManager.selectedRole)
            }
        }
    }
}

#Preview("ContentView with Logo") {
    ContentView()
        .modelContainer(for: [User.self, Attendance.self], inMemory: true)
}
