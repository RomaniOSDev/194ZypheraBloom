import Foundation

enum AppExternalLink: String {
    case privacyPolicy = "https://zyphera194bloom.site/privacy/220"
    case termsOfService = "https://zyphera194bloom.site/terms/220"

    var url: URL? {
        URL(string: rawValue)
    }
}
