//
//  AuthenticationManager.swift
//  AGN APP
//
//  Created by Hari Preeth P on 05/01/26.
//

import Foundation
import SwiftData
import Observation

@Observable
class AuthenticationManager {
    var currentUser: User?
    var isAuthenticated: Bool = false
    var selectedRole: UserRole? = nil
    
    init() {}
    
    // MARK: Owner login with username/password
    func login(username: String, password: String, role: UserRole, modelContext: ModelContext) -> Bool {
        let usernameValue = username
        let passwordValue = password
        let roleValue = role.rawValue
        
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate<User> { user in
                user.username == usernameValue && user.password == passwordValue && user.role == roleValue
            }
        )
        
        do {
            let users = try modelContext.fetch(descriptor)
            if let user = users.first {
                currentUser = user
                isAuthenticated = true
                return true
            }
        } catch {
            print("Login error: \(error)")
        }
        
        return false
    }
    
    // MARK: Worker login with workerId + code
    func loginWorker(workerId: String, code: String, modelContext: ModelContext) -> Bool {
        let workerRole = UserRole.worker.rawValue
        let workerIdValue = workerId
        let codeValue = code
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate<User> { user in
                user.role == workerRole &&
                (user.workerId ?? user.username) == workerIdValue &&
                (user.workerCode ?? "") == codeValue
            }
        )
        
        do {
            let users = try modelContext.fetch(descriptor)
            if users.isEmpty {
                print("Worker login failed: no match for id=\(workerIdValue)")
            }
            if let user = users.first {
                currentUser = user
                isAuthenticated = true
                return true
            }
            print("Worker login failed: code mismatch for id=\(workerIdValue)")
        } catch {
            print("Worker login error: \(error)")
        }
        return false
    }
    
    // MARK: Sign up helpers
    func signUp(username: String, password: String, role: UserRole, name: String, modelContext: ModelContext) -> Bool {
        // Check if username already exists
        let usernameValue = username
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate<User> { user in
                user.username == usernameValue
            }
        )
        
        do {
            let existingUsers = try modelContext.fetch(descriptor)
            if !existingUsers.isEmpty {
                return false // Username already exists
            }
            
            // Create new user
            let newUser = User(username: username, password: password, role: role, name: name)
            modelContext.insert(newUser)
            try modelContext.save()
            return true
        } catch {
            print("Sign up error: \(error)")
            return false
        }
    }
    
    // Worker signup removed per requirements (workers are pre-created with id + code).
    
    func logout() {
        currentUser = nil
        isAuthenticated = false
        selectedRole = nil
    }
    
    func initializeDefaultUsers(modelContext: ModelContext) {
        let descriptor = FetchDescriptor<User>()
        
        do {
            let existingUsers = try modelContext.fetch(descriptor)
            if existingUsers.isEmpty {
                // Create default owner
                let owner = User(username: "owner", password: "owner123", role: .owner, name: "Owner")
                modelContext.insert(owner)
                
                // Create default worker (demo)
                let worker = User(username: "W001", password: "", role: .worker, name: "Demo Worker", mobileNumber: nil, alternateMobile: nil, workerId: "W001", workerCode: "123456")
                modelContext.insert(worker)
                
                try? modelContext.save()
            } else {
                // Ensure existing workers have workerId/workerCode defaults
                var needsSave = false
                for user in existingUsers where user.userRole == .worker {
                    if user.workerId == nil || user.workerId?.isEmpty == true {
                        user.workerId = user.username
                        needsSave = true
                    }
                    if user.workerCode == nil || user.workerCode?.isEmpty == true {
                        user.workerCode = "123456"
                        needsSave = true
                    }
                }
                if needsSave {
                    try? modelContext.save()
                }
            }
        } catch {
            print("Error initializing users: \(error)")
        }
    }
}

