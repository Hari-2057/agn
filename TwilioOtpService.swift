//
//  TwilioOtpService.swift
//  AGN APP
//
//  Created by Assistant on 06/01/26.
//

import Foundation

struct TwilioConfig {
    let accountSid: String
    let authToken: String
    let verifyServiceSid: String
    
    var isValid: Bool {
        !accountSid.isEmpty && !authToken.isEmpty && !verifyServiceSid.isEmpty
    }
}

protocol OtpService {
    /// Sends an OTP to the given mobile number. Returns true on success.
    func sendOtp(to mobile: String) async -> Bool
    /// Verifies the OTP for the given mobile number. Returns true on success.
    func verifyOtp(for mobile: String, code: String) async -> Bool
}

final class TwilioOtpService: OtpService {
    private let config: TwilioConfig
    private let session: URLSession
    
    init(config: TwilioConfig, session: URLSession = .shared) {
        self.config = config
        self.session = session
    }
    
    func sendOtp(to mobile: String) async -> Bool {
        guard config.isValid,
              let url = URL(string: "https://verify.twilio.com/v2/Services/\(config.verifyServiceSid)/Verifications") else {
            return false
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(basicAuthHeader(), forHTTPHeaderField: "Authorization")
        let body = "To=\(mobile.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? mobile)&Channel=sms"
        request.httpBody = body.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                print("Twilio send OTP failed: \(String(data: data, encoding: .utf8) ?? "")")
                return false
            }
            return true
        } catch {
            print("Twilio send OTP error: \(error)")
            return false
        }
    }
    
    func verifyOtp(for mobile: String, code: String) async -> Bool {
        guard config.isValid,
              let url = URL(string: "https://verify.twilio.com/v2/Services/\(config.verifyServiceSid)/VerificationCheck") else {
            return false
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(basicAuthHeader(), forHTTPHeaderField: "Authorization")
        let body = "To=\(mobile.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? mobile)&Code=\(code)"
        request.httpBody = body.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                print("Twilio verify OTP failed: \(String(data: data, encoding: .utf8) ?? "")")
                return false
            }
            return true
        } catch {
            print("Twilio verify OTP error: \(error)")
            return false
        }
    }
    
    private func basicAuthHeader() -> String {
        let creds = "\(config.accountSid):\(config.authToken)"
        let encoded = Data(creds.utf8).base64EncodedString()
        return "Basic \(encoded)"
    }
}

/// Simple local OTP service for development (no external provider).
/// Generates a 6-digit code, stores it in memory, and prints it to the console.
final class LocalOtpService: OtpService {
    private var store: [String: String] = [:] // mobile -> otp
    
    func sendOtp(to mobile: String) async -> Bool {
        let otp = String(format: "%06d", Int.random(in: 0...999_999))
        store[mobile] = otp
        print("LOCAL OTP for \(mobile): \(otp)")
        return true
    }
    
    func verifyOtp(for mobile: String, code: String) async -> Bool {
        guard let expected = store[mobile], expected == code else { return false }
        // Optionally clear after first use
        store.removeValue(forKey: mobile)
        return true
    }
}

