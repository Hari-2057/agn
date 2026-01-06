//
//  RoleSelectionView.swift
//  AGN APP
//
//  Created by Hari Preeth P on 05/01/26.
//

import SwiftUI

struct RoleSelectionView: View {
    @Binding var selectedRole: UserRole?
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.88, blue: 0.55).opacity(0.3),
                    Color(red: 0.85, green: 0.70, blue: 0.35).opacity(0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Logo
                LogoView()
                
                Text("AGN Attendance")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        .linearGradient(
                            colors: [
                                Color(red: 0.15, green: 0.10, blue: 0.05),
                                Color(red: 0.25, green: 0.18, blue: 0.12)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text("Select Your Role")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                
                // Role Selection Buttons
                VStack(spacing: 20) {
                    // Worker Button
                    Button(action: {
                        selectedRole = .worker
                    }) {
                        HStack {
                            Image(systemName: "person.fill")
                                .font(.title2)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Worker")
                                    .font(.headline)
                                Text("Submit your attendance")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.85, green: 0.70, blue: 0.35),
                                    Color(red: 0.75, green: 0.60, blue: 0.25)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(15)
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                    }
                    
                    // Owner Button
                    Button(action: {
                        selectedRole = .owner
                    }) {
                        HStack {
                            Image(systemName: "person.crop.circle.fill.badge.checkmark")
                                .font(.title2)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Owner")
                                    .font(.headline)
                                Text("View attendance records")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.65, green: 0.50, blue: 0.35),
                                    Color(red: 0.55, green: 0.40, blue: 0.25)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(15)
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                    }
                }
                .padding(.horizontal, 30)
                
                Spacer()
            }
        }
    }
}

