import Foundation
import Security

enum SecretRead: Equatable {
    case value(String)
    case missing
    case unavailable(OSStatus)
}

/// Storage for credentials that must not land in the preferences plist.
protocol SecretStore {
    func read(forAccount account: String) -> SecretRead
    /// Stores `value`, or removes the item when `value` is empty. Returns false if the write failed.
    @discardableResult
    func set(_ value: String, forAccount account: String) -> Bool
}

/// Generic-password items. macOS keeps the file-based login keychain for unsigned SwiftPM builds;
/// iOS uses the access group shared by its app and widget.
struct KeychainStore: SecretStore {
    let service: String
    let accessGroup: String?

    init(service: String? = nil) {
        #if os(iOS)
        self.service = service ?? "PoolserIOS"
        accessGroup = Bundle.main.object(forInfoDictionaryKey: "PoolserKeychainGroup") as? String
        #else
        self.service = service ?? Bundle.main.bundleIdentifier ?? "Poolser"
        accessGroup = nil
        #endif
    }

    func read(forAccount account: String) -> SecretRead {
        var query = baseQuery(account: account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound { return .missing }
        guard status == errSecSuccess else { return .unavailable(status) }
        guard let data = result as? Data, let value = String(data: data, encoding: .utf8) else {
            return .unavailable(errSecDecode)
        }
        return .value(value)
    }

    @discardableResult
    func set(_ value: String, forAccount account: String) -> Bool {
        let query = baseQuery(account: account)
        guard !value.isEmpty else {
            let status = SecItemDelete(query as CFDictionary)
            return status == errSecSuccess || status == errSecItemNotFound
        }
        let data = Data(value.utf8)
        // Update in place so the item keeps its access control list.
        let status = SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status != errSecItemNotFound { return status == errSecSuccess }
        var add = query
        add[kSecValueData as String] = data
        return SecItemAdd(add as CFDictionary, nil) == errSecSuccess
    }

    private func baseQuery(account: String) -> [String: Any] {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        if let accessGroup { query[kSecAttrAccessGroup as String] = accessGroup }
        return query
    }
}
