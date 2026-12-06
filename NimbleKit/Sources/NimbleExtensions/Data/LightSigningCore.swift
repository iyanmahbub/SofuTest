// SPDX-License-Identifier: GPL-3.0-or-later
// Security bridge adapted from SayoSign Core.swift; see CNativeSigning/NOTICE.
import Foundation
import Security
import CNativeSigning

public struct LightSigningError: LocalizedError {
    public let message: String
    public var errorDescription: String? { message }
}

private final class SigningKeyBox {
    let key: SecKey
    init(_ key: SecKey) { self.key = key }
}

private let lightSignature: sayo_rsa_sign_fn = { context, message, count, output in
    guard let context, let message, let output else { return -1 }
    let key = Unmanaged<SigningKeyBox>.fromOpaque(context).takeUnretainedValue().key
    let data = Data(bytes: message, count: count)
    guard let signature = SecKeyCreateSignature(key, .rsaSignatureMessagePKCS1v15SHA256, data as CFData, nil) as Data? else { return -1 }
    sayo_buf_init(output)
    return signature.withUnsafeBytes { sayo_buf_append(output, $0.baseAddress, signature.count) }
}

public enum LightSigningCore {
    public static func sign(app: URL, p12: Data, password: String, profile: Data, entitlements: URL? = nil) throws {
        var items: CFArray?
        let status = SecPKCS12Import(p12 as CFData, [kSecImportExportPassphrase as String: password] as CFDictionary, &items)
        guard status == errSecSuccess, let first = (items as? [[String: Any]])?.first,
              let reference = first[kSecImportItemIdentity as String] else {
            throw LightSigningError(message: "Native signer could not import this PKCS#12 identity (\(status)).")
        }
        let identity = reference as! SecIdentity
        var key: SecKey?
        var certificate: SecCertificate?
        guard SecIdentityCopyPrivateKey(identity, &key) == errSecSuccess,
              SecIdentityCopyCertificate(identity, &certificate) == errSecSuccess,
              let key, let certificate,
              SecKeyIsAlgorithmSupported(key, .sign, .rsaSignatureMessagePKCS1v15SHA256) else {
            throw LightSigningError(message: "Native signer requires an RSA signing identity.")
        }
        if let entitlements {
            let value = try PropertyListSerialization.propertyList(from: Data(contentsOf: entitlements), format: nil)
            guard value is [String: Any] else { throw LightSigningError(message: "Entitlements must be a property-list dictionary.") }
        }
        let der = SecCertificateCopyData(certificate) as Data
        let certBytes = UnsafeMutablePointer<UInt8>.allocate(capacity: max(1, der.count))
        der.copyBytes(to: certBytes, count: der.count)
        defer { certBytes.deallocate() }
        var chainPointers = [UnsafePointer<UInt8>?](repeating: nil, count: 8)
        var chainSizes = [Int](repeating: 0, count: 8)
        let chainCount = sayo_apple_chain(certBytes, der.count, &chainPointers, &chainSizes, 8)
        guard chainCount > 0 else { throw LightSigningError(message: "Native signer does not recognize this Apple certificate chain.") }
        let keyContext = Unmanaged.passRetained(SigningKeyBox(key)).toOpaque()
        defer { Unmanaged<SigningKeyBox>.fromOpaque(keyContext).release() }
        let entitlementPath = entitlements.flatMap { strdup($0.path) }
        defer { if let path = entitlementPath { free(path) } }
        var options = sayo_sign_options()
        options.entitlements_xml_path = entitlementPath.map { UnsafePointer($0) }
        let result = profile.withUnsafeBytes { bytes in
            chainPointers.withUnsafeMutableBufferPointer { pointers in
                chainSizes.withUnsafeBufferPointer { sizes in
                    var signer = sayo_identity(cert_der: UnsafePointer(certBytes), cert_len: der.count,
                                               chain_der: pointers.baseAddress, chain_len: sizes.baseAddress,
                                               chain_count: chainCount, sign: lightSignature, sign_ctx: keyContext)
                    return sayo_sign_app(app.path, bytes.bindMemory(to: UInt8.self).baseAddress, profile.count, &signer, &options, nil, nil)
                }
            }
        }
        guard result == 0 else { throw LightSigningError(message: String(cString: sayo_last_error())) }
    }
}
