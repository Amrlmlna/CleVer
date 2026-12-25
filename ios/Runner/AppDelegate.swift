import Flutter
import Security
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let deviceIdChannel = "com.clevermaster.app/device_id"
  private let keychainService = "com.clevermaster.app.device_id"
  private let keychainAccount = "persistent_id"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: deviceIdChannel,
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        guard call.method == "getPersistentId" else {
          result(FlutterMethodNotImplemented)
          return
        }
        result(self?.getOrCreateKeychainDeviceId())
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func getOrCreateKeychainDeviceId() -> String? {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: keychainService,
      kSecAttrAccount as String: keychainAccount,
      kSecReturnData as String: true,
      kSecMatchLimit as String: kSecMatchLimitOne,
    ]

    var item: CFTypeRef?
    if SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
       let data = item as? Data,
       let existing = String(data: data, encoding: .utf8),
       !existing.isEmpty {
      return existing
    }

    let newId = UUID().uuidString
    guard let data = newId.data(using: .utf8) else { return nil }

    let addQuery: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: keychainService,
      kSecAttrAccount as String: keychainAccount,
      kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
      kSecValueData as String: data,
    ]

    SecItemDelete(addQuery as CFDictionary)
    let status = SecItemAdd(addQuery as CFDictionary, nil)
    return status == errSecSuccess ? newId : nil
  }
}
