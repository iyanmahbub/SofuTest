//
//  NovaDNSDynamic.swift
//  RyukSign
//
//  Ported from NexSideloading/NexStore
//

import Foundation

public enum NovaDNSDynamic {
    public static func sendRequest(endpoint: String) async {
        guard let url = URL(string: "https://api.novadev.vip/api/novadns-dynamic/\(endpoint)") else {
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 8
        _ = try? await URLSession.shared.data(for: request)
    }
}
