////
////  UWInitializer.swift
////  Hosted plugin
////

import Foundation
import UIKit
import PassKit
//


public final class UWInitializer {

    public let request: [String: Any]

    public init(paymentRequest: PaymentRequest) {
        self.request = paymentRequest.toDictionary()
    }
}


// MARK: - Apple Pay Helper
extension UWInitializer {

    /// Generates Apple Pay payment token payload (Swift-safe)


    public static func generatePaymentKey(payment: PKPayment) -> String {
        guard let payload = generatePaymentTokenPayload(payment: payment) else {
            return ""
        }

        do {
            let jsonData = try JSONSerialization.data(withJSONObject: payload, options: [])
            return String(data: jsonData, encoding: .utf8) ?? ""
        } catch {
            print("Apple Pay JSON conversion failed: \(error)")
            return ""
        }
    }

    static func generatePaymentTokenPayload(payment: PKPayment) -> [String: Any]? {
        let method = payment.token.paymentMethod
        let paymentData = payment.token.paymentData

        print("Payment Data Length:", paymentData.count)

        guard !paymentData.isEmpty else {
            print("ERROR: Apple Pay paymentData is empty")
            return nil
        }

        do {
            let paymentTokenJSON = try JSONSerialization.jsonObject(with: paymentData, options: [])
            let payload: [String: Any] = [
                "paymentData": paymentTokenJSON,
                "paymentMethod": [
                    "displayName": method.displayName ?? "",
                    "network": method.network?.rawValue ?? "",
                    "type": paymentMethodType(method.type)
                ],
                "transactionIdentifier": payment.token.transactionIdentifier
            ]

            guard JSONSerialization.isValidJSONObject(payload) else {
                print("ERROR: Invalid Apple Pay JSON payload")
                return nil
            }

            print("Apple Pay JSON generated successfully")
            return payload
        } catch {
            print("Apple Pay JSON conversion failed: \(error)")
            return nil
        }
    }

    private static func paymentMethodType(_ type: PKPaymentMethodType) -> String {
        switch type {
        case .debit:
            return "debit"
        case .credit:
            return "credit"
        case .prepaid:
            return "prepaid"
        case .store:
            return "store"
        default:
            return "unknown"
        }
    }

}
