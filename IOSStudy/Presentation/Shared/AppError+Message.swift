import SwiftUI

extension AppError {
    var title: LocalizedStringKey {
        switch self {
        case .offline: "No Internet Connection"
        case .notFound: "Product Not Found"
        default: "Something Went Wrong"
        }
    }

    var message: LocalizedStringKey {
        switch self {
        case .offline: "Check your connection and try again."
        case .timeout: "The server took too long to respond. Please try again."
        case .notFound: "This product is no longer available."
        case .tooManyRequests: "Too many requests. Please wait a moment and try again."
        case .server: "The server is having a problem. Please try again later."
        case .invalidData: "The server returned data this app can't read."
        case .unknown: "An unexpected error occurred. Please try again."
        }
    }

    var systemImage: String {
        switch self {
        case .offline: "wifi.slash"
        case .notFound: "questionmark.square.dashed"
        default: "exclamationmark.triangle"
        }
    }
}
