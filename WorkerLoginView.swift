//
//  WorkerLoginView.swift
//  AGN APP
//
//  Created by Hari Preeth P on 05/01/26.
//

import SwiftUI
import SwiftData

struct WorkerLoginView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var authManager: AuthenticationManager
    
    @State private var workerId: String = ""
    @State private var workerCode: String = ""
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    @State private var isLoggingIn: Bool = false
    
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
            
            VStack(spacing: 30) {
                // Back Button
                HStack {
                    Button(action: {
                        authManager.selectedRole = nil
                    }) {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .foregroundColor(.primary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 30)
                .padding(.top, 20)
                
                Spacer()
                
                // Logo
                LogoView()
                
                Text("Worker Login")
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
                
                // Login Form
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Worker ID")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        TextField("Enter worker ID", text: $workerId)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Code")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        SecureField("Enter code", text: $workerCode)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    if showError {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    Button(action: handleLogin) {
                        Text(isLoggingIn ? "Signing In..." : "Sign In")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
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
                            .cornerRadius(10)
                            .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
                    }
                    .padding(.top, 10)
                    .disabled(isLoggingIn)
                }
                .padding(30)
                .background(.ultraThinMaterial)
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                .padding(.horizontal, 30)
                
                Spacer()
            }
        }
        .onAppear {
            authManager.initializeDefaultUsers(modelContext: modelContext)
        }
    }
    
    private func handleLogin() {
        showError = false
        
        guard !workerId.isEmpty, !workerCode.isEmpty else {
            errorMessage = "Enter worker ID and code"
            showError = true
            return
        }
        
        isLoggingIn = true
        defer { isLoggingIn = false }
        
        if authManager.loginWorker(workerId: workerId, code: workerCode, modelContext: modelContext) {
            workerId = ""
            workerCode = ""
        } else {
            errorMessage = "Invalid ID or code"
            showError = true
        }
    }
}

