//
//  OwnerLoginView.swift
//  AGN APP
//
//  Created by Hari Preeth P on 05/01/26.
//

import SwiftUI
import SwiftData

struct OwnerLoginView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var authManager: AuthenticationManager
    
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    @State private var showSignUp: Bool = false
    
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
                
                Text("Owner Login")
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
                        Text("Username")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        TextField("Enter username", text: $username)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        SecureField("Enter password", text: $password)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    if showError {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    Button(action: handleLogin) {
                        Text("Login")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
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
                            .cornerRadius(10)
                            .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
                    }
                    .padding(.top, 10)
                    
                    // Sign Up Button
                    Button(action: {
                        showSignUp = true
                    }) {
                        Text("Don't have an account? Sign Up")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                    .padding(.top, 10)
                }
                .padding(30)
                .background(.ultraThinMaterial)
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                .padding(.horizontal, 30)
                
                Spacer()
            }
        }
        .sheet(isPresented: $showSignUp) {
            OwnerSignUpView(authManager: authManager, isPresented: $showSignUp)
        }
        .onAppear {
            authManager.initializeDefaultUsers(modelContext: modelContext)
        }
    }
    
    private func handleLogin() {
        showError = false
        
        guard !username.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter both username and password"
            showError = true
            return
        }
        
        if authManager.login(username: username, password: password, role: .owner, modelContext: modelContext) {
            username = ""
            password = ""
        } else {
            errorMessage = "Invalid username or password"
            showError = true
        }
    }
}

struct OwnerSignUpView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var authManager: AuthenticationManager
    @Binding var isPresented: Bool
    
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var name: String = ""
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    
    var body: some View {
        NavigationStack {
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
                
                VStack(spacing: 20) {
                    LogoView()
                        .frame(maxWidth: 150, maxHeight: 150)
                    
                    Text("Owner Sign Up")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    VStack(spacing: 15) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Full Name")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            TextField("Enter your name", text: $name)
                                .textFieldStyle(.roundedBorder)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Username")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            TextField("Choose a username", text: $username)
                                .textFieldStyle(.roundedBorder)
                                .autocapitalization(.none)
                                .autocorrectionDisabled()
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            SecureField("Enter password", text: $password)
                                .textFieldStyle(.roundedBorder)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Confirm Password")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            SecureField("Confirm password", text: $confirmPassword)
                                .textFieldStyle(.roundedBorder)
                        }
                        
                        if showError {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        
                        Button(action: handleSignUp) {
                            Text("Sign Up")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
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
                                .cornerRadius(10)
                        }
                        .padding(.top, 10)
                    }
                    .padding(30)
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    .padding(.horizontal, 30)
                }
                .padding()
            }
            .navigationTitle("Sign Up")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
        }
    }
    
    private func handleSignUp() {
        showError = false
        
        guard !name.isEmpty, !username.isEmpty, !password.isEmpty, !confirmPassword.isEmpty else {
            errorMessage = "Please fill in all fields"
            showError = true
            return
        }
        
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            showError = true
            return
        }
        
        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters"
            showError = true
            return
        }
        
        if authManager.signUp(username: username, password: password, role: .owner, name: name, modelContext: modelContext) {
            isPresented = false
            // Auto login after sign up
            _ = authManager.login(username: username, password: password, role: .owner, modelContext: modelContext)
        } else {
            errorMessage = "Username already exists"
            showError = true
        }
    }
}

